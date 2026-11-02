"""Protect release selection and review submission from unrelated Cloud builds."""
import io
import os
from pathlib import Path
import sys
import unittest
import urllib.error
from unittest.mock import MagicMock, patch

sys.path.insert(0, str(Path(__file__).parents[1]))
import submit_release as release  # noqa: E402


def run(identifier, sha="a" * 40, progress="COMPLETE", status="SUCCEEDED", number=1):
    return {"id": identifier, "attributes": {"sourceCommit": {"commitSha": sha},
            "executionProgress": progress, "completionStatus": status, "number": number}}


class ReleaseSelectionTests(unittest.TestCase):
    def test_tag_requires_numeric_release_version(self):
        self.assertEqual(release.release_version("release-1.2.3"), "1.2.3")
        for tag in ["v1.2.3", "release-", "release-1.2-beta", "release-1.2.3/other"]:
            with self.subTest(tag=tag), self.assertRaises(ValueError):
                release.release_version(tag)

    def test_only_exact_commit_can_be_released(self):
        self.assertIsNone(release.matching_run([run("other", sha="b" * 40)], "a" * 40))
        self.assertEqual(release.matching_run([run("correct")], "a" * 40)["id"], "correct")

    def test_queued_run_without_source_commit_is_ignored(self):
        queued = run("queued")
        queued["attributes"]["sourceCommit"] = None
        self.assertIsNone(release.matching_run([queued], "a" * 40))

    def test_newest_retry_is_selected_instead_of_old_success(self):
        latest = run("retry", progress="RUNNING", status=None, number=2)
        self.assertEqual(release.matching_run([run("old"), latest], "a" * 40)["id"], "retry")

    def test_failed_cloud_gate_is_not_accepted(self):
        for status in ["FAILED", "CANCELED", "ERRORED"]:
            with self.subTest(status=status), self.assertRaises(RuntimeError):
                release.cloud_succeeded(run("failed", status=status))
        self.assertFalse(release.cloud_succeeded(run("pending", progress="RUNNING", status=None)))
        self.assertTrue(release.cloud_succeeded(run("passed")))

    def test_internal_only_or_unprocessed_build_is_never_released(self):
        for attrs in [{"processingState": "VALID", "buildAudienceType": "INTERNAL_ONLY"},
                      {"processingState": "PROCESSING", "buildAudienceType": "APP_STORE_ELIGIBLE"}]:
            self.assertFalse(release.build_ready({"attributes": attrs}))
        self.assertTrue(release.build_ready({"attributes": {
            "processingState": "VALID", "buildAudienceType": "APP_STORE_ELIGIBLE"}}))

    def test_invalid_build_fails(self):
        with self.assertRaises(RuntimeError):
            release.build_ready({"attributes": {"processingState": "INVALID"}})

    def test_wait_is_bounded_without_sleeping(self):
        clock = iter([0, 0, 2])
        with self.assertRaisesRegex(TimeoutError, "^m$"):
            release.wait_until(lambda: None, deadline=1, message="m", now=lambda: next(clock), sleep=lambda _: None)

    def test_wait_checks_once_even_after_the_deadline(self):
        self.assertEqual(release.wait_until(lambda: "x", deadline=0, message="m", now=lambda: 1,
                                            sleep=lambda _: self.fail("Must not sleep")), "x")

    def test_get_or_none_treats_only_404_as_missing(self):
        def api(status):
            def call(path):
                raise release.AppStoreAPIError(status, path)
            return call
        self.assertIsNone(release.get_or_none(api(404), "/v1/builds/x"))
        self.assertEqual(release.get_or_none(lambda path: {"data": path}, "/v1/builds/x"), {"data": "/v1/builds/x"})
        with self.assertRaises(release.AppStoreAPIError) as error:
            release.get_or_none(api(403), "/v1/builds/x")
        self.assertEqual(error.exception.status, 403)

    def test_successful_empty_response_is_supported(self):
        response = MagicMock()
        response.status = 204
        response.__enter__.return_value = response
        response.read.return_value = b""
        jwt = MagicMock(encode=MagicMock(return_value="token"))
        with patch.dict(os.environ, {}, clear=True), patch.dict(sys.modules, {"jwt": jwt}), \
                patch("urllib.request.urlopen", return_value=response):
            api = release.AppStoreAPI("issuer", "key", "private key")
            self.assertEqual(api("/v1/betaGroups/group/relationships/builds", "POST", {"data": []}), {})
        claims, key = jwt.encode.call_args.args
        self.assertEqual((claims["iss"], key, jwt.encode.call_args.kwargs["headers"]), ("issuer", "private key", {"kid": "key"}))


    def test_non_json_error_body_keeps_the_http_status(self):
        error = urllib.error.HTTPError(release.API_ROOT + "/v1/apps", 502, "Bad Gateway", {},
                                       io.BytesIO(b"<html>Bad Gateway</html>"))
        jwt = MagicMock(encode=MagicMock(return_value="token"))
        with patch.dict(sys.modules, {"jwt": jwt}), patch("urllib.request.urlopen", side_effect=error):
            with self.assertRaises(release.AppStoreAPIError) as raised:
                release.AppStoreAPI("issuer", "key", "private key")("/v1/apps")
        self.assertEqual(raised.exception.status, 502)
        self.assertEqual(str(raised.exception), "App Store Connect HTTP 502: Bad Gateway")

class CloudBuildTests(unittest.TestCase):
    def api(self, path):
        if path.startswith("/v1/ciWorkflows/"):
            return {"data": [run("unrelated", sha="b" * 40), run("release-run")]}
        direct = path == "/v1/builds/build?include=app,preReleaseVersion"
        if not direct:
            self.assertEqual(path, "/v1/ciBuildRuns/release-run/builds?include=app,preReleaseVersion")
        result = {"data": [{"id": "build", "attributes": {
            "processingState": "VALID", "buildAudienceType": "APP_STORE_ELIGIBLE"},
            "relationships": {"app": {"data": {"id": release.APP_ID}},
                              "preReleaseVersion": {"data": {"id": "prerelease"}}}}],
                "included": [{"id": "prerelease", "type": "preReleaseVersions",
                              "attributes": {"version": "1.2.3"}}]}
        if direct:
            result["data"] = result["data"][0]
        return result

    def test_selects_build_from_exact_successful_release_cloud_run(self):
        self.assertEqual(release.release_build(self.api, "a" * 40, "1.2.3", float("inf"))["id"], "build")

    def test_cloud_relationship_placeholder_is_hydrated_by_exact_build_id(self):
        def api(path):
            if path.startswith("/v1/ciWorkflows/"):
                return self.api(path)
            if path.startswith("/v1/ciBuildRuns/"):
                return {"data": [{"id": "build", "attributes": {"processingState": None},
                                  "relationships": {"app": {"data": None}}}]}
            return self.api(path)
        with patch.object(release, "wait_until", side_effect=lambda check, deadline, message: check()):
            self.assertEqual(release.release_build(api, "a" * 40, "1.2.3", 1)["id"], "build")

    def test_exact_linked_build_not_registered_yet_keeps_waiting(self):
        def api(path):
            if path.startswith("/v1/builds/"):
                raise release.AppStoreAPIError(404, "Upload is not registered yet")
            return self.api(path)
        with patch.object(release, "wait_until", side_effect=lambda check, deadline, message: check()):
            self.assertIsNone(release.release_build(api, "a" * 40, "1.2.3", 1))

    def test_linked_build_authorization_failure_is_not_treated_as_pending(self):
        def api(path):
            if path.startswith("/v1/builds/"):
                raise release.AppStoreAPIError(403, "Not authorized")
            return self.api(path)
        with patch.object(release, "wait_until", side_effect=lambda check, deadline, message: check()):
            with self.assertRaises(release.AppStoreAPIError) as error:
                release.release_build(api, "a" * 40, "1.2.3", 1)
        self.assertEqual(error.exception.status, 403)

    def test_missing_workflow_resource_is_not_treated_as_pending_upload(self):
        def api(path):
            raise release.AppStoreAPIError(404, "Workflow no longer exists")
        with patch.object(release, "wait_until", side_effect=lambda check, deadline, message: check()):
            with self.assertRaises(release.AppStoreAPIError) as error:
                release.release_build(api, "a" * 40, "1.2.3", 1)
        self.assertEqual(error.exception.status, 404)

    def test_cloud_upload_placeholder_waits_for_apple_metadata(self):
        # Real Cloud response shape while upload registration is still in progress.
        result = {"data": [{"id": "upload-placeholder", "attributes": {
            "version": None, "processingState": None, "buildAudienceType": None},
            "relationships": {"app": {"data": None},
                              "preReleaseVersion": {"links": {}}}}], "included": []}
        self.assertIsNone(release.release_candidate(result, "1.2.3"))

    def test_valid_build_waits_for_missing_prerelease_relationship(self):
        result = self.api("/v1/ciBuildRuns/release-run/builds?include=app,preReleaseVersion")
        result["data"][0]["relationships"]["preReleaseVersion"]["data"] = None
        self.assertIsNone(release.release_candidate(result, "1.2.3"))

    def test_tag_must_match_uploaded_marketing_version(self):
        with self.assertRaisesRegex(RuntimeError, "marketing version"):
            release.release_build(self.api, "a" * 40, "2.0.0", float("inf"))


class ReviewTests(unittest.TestCase):
    def setUp(self):
        self.writes = []
        self.version = {"id": "version", "attributes": {
            "versionString": "1.2.3", "appStoreState": "PREPARE_FOR_SUBMISSION",
            "platform": "IOS"}}
        self.submissions = []
        self.items = []

    def api(self, path, method="GET", body=None):
        if method != "GET":
            self.writes.append((path, method, body))
            if path == "/v1/reviewSubmissions":
                return {"data": {"id": "new-review"}}
            return {"data": {}}
        if path.endswith("/appStoreVersions"):
            return {"data": [self.version]}
        if path.endswith("/reviewSubmissions"):
            return {"data": self.submissions}
        if path.endswith("/items"):
            return {"data": self.items}
        if path.endswith("/relationships/build"):
            return {"data": {"type": "builds", "id": "build"}}
        raise AssertionError(path)

    def test_prepared_version_submits_only_selected_build_with_automatic_release(self):
        result = release.submit_for_review(self.api, "app", "1.2.3", "build")
        self.assertEqual(result, "new-review")
        version_patch = self.writes[0][2]["data"]
        self.assertEqual(version_patch["attributes"]["releaseType"], "AFTER_APPROVAL")
        self.assertEqual(version_patch["relationships"]["build"]["data"]["id"], "build")
        item = self.writes[2][2]["data"]["relationships"]
        self.assertEqual(item["appStoreVersion"]["data"]["id"], "version")
        self.assertEqual(self.writes[-1][2]["data"]["attributes"], {"submitted": True})

    def test_missing_matching_metadata_does_not_modify_anything(self):
        with self.assertRaisesRegex(RuntimeError, "Prepare App Store metadata"):
            release.submit_for_review(self.api, "app", "9.9.9", "build")
        self.assertEqual(self.writes, [])

    def test_retry_reuses_only_matching_draft_submission(self):
        self.submissions = [{"id": "draft", "attributes": {"state": "READY_FOR_REVIEW"}}]
        self.items = [{"relationships": {"appStoreVersion": {"data": {"id": "version"}}}}]
        self.assertEqual(release.submit_for_review(self.api, "app", "1.2.3", "build"), "draft")
        self.assertFalse(any(method == "POST" for _, method, _ in self.writes))

    def test_draft_with_unrelated_items_is_not_submitted(self):
        self.submissions = [{"id": "draft", "attributes": {"state": "READY_FOR_REVIEW"}}]
        self.items = [{"relationships": {"appStoreVersion": {"data": {"id": "other"}}}}]
        with self.assertRaisesRegex(RuntimeError, "unrelated"):
            release.submit_for_review(self.api, "app", "1.2.3", "build")
        self.assertEqual(self.writes, [])

    def test_non_version_draft_item_is_rejected_without_mutation(self):
        self.submissions = [{"id": "draft", "attributes": {"state": "READY_FOR_REVIEW"}}]
        self.items = [{"relationships": {"appStoreVersion": {"data": None}}}]
        with self.assertRaisesRegex(RuntimeError, "unrelated"):
            release.submit_for_review(self.api, "app", "1.2.3", "build")
        self.assertEqual(self.writes, [])

    def test_already_submitted_version_is_idempotent_for_same_build(self):
        self.version["attributes"]["appStoreState"] = "WAITING_FOR_REVIEW"
        self.assertEqual(release.submit_for_review(self.api, "app", "1.2.3", "build"), "already submitted")
        self.assertEqual(self.writes, [])

    def test_already_submitted_version_rejects_different_build(self):
        self.version["attributes"]["appStoreState"] = "WAITING_FOR_REVIEW"
        with self.assertRaisesRegex(RuntimeError, "different build"):
            release.submit_for_review(self.api, "app", "1.2.3", "other-build")
        self.assertEqual(self.writes, [])


if __name__ == "__main__":
    unittest.main()
