"""Local distribution must preserve verified artifact provenance and exact build selection."""
import hashlib
import json
import os
from pathlib import Path
import tarfile
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).parents[1]))
import distribute  # noqa: E402


def build(identifier="exact", number="42", version="1.0.0", app="6828951924", state="VALID",
          audience="APP_STORE_ELIGIBLE", expired=False):
    return {"data": {"id": identifier, "attributes": {"version": number,
            "processingState": state, "buildAudienceType": audience, "expired": expired}, "relationships": {
                "app": {"data": {"id": app}}, "preReleaseVersion": {"data": {"id": "version"}}}},
            "included": [{"type": "preReleaseVersions", "id": "version",
                          "attributes": {"version": version}}]}


def attach_artifacts(root, manifest):
    archive = root / "FitnessTimer.xcarchive"
    archive.mkdir()
    (archive / "Info.plist").write_bytes(b"archive")
    (root / "source.tar").write_bytes(b"committed tar")
    (root / "verification.log").write_bytes(b"successful checks")
    manifest.update({"archive": archive.name, "archive_sha256": distribute.directory_digest(archive),
                     "source_tar_sha256": distribute.digest(root / "source.tar"),
                     "verification_log_sha256": distribute.digest(root / "verification.log")})


class LocalDistributionTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.ipa = self.root / "FitnessTimer.ipa"
        self.ipa.write_bytes(b"verified export")
        self.manifest = {"schema": 1, "sha": "a" * 40, "app_id": "6828951924", "team": "ZHKQWG3G6W",
                         "version": "1.0.0", "build_number": "42", "ipa": "FitnessTimer.ipa",
                         "ipa_sha256": hashlib.sha256(self.ipa.read_bytes()).hexdigest()}
        attach_artifacts(self.root, self.manifest)
        self.path = self.root / "manifest.json"
        self.save()

    def save(self):
        self.path.write_text(json.dumps(self.manifest))

    def test_automatic_notifications_are_enabled_and_idempotent(self):
        enabled = False
        writes = []
        def api(endpoint, method="GET", body=None):
            nonlocal enabled
            if method == "PATCH":
                self.assertEqual(endpoint, "/v1/buildBetaDetails/detail")
                self.assertTrue(body["data"]["attributes"]["autoNotifyEnabled"])
                enabled = True
                writes.append(endpoint)
            return {"data": {"id": "detail", "attributes": {"autoNotifyEnabled": enabled}}}
        distribute.enable_auto_notify(api, "exact")
        distribute.enable_auto_notify(api, "exact")
        self.assertEqual(writes, ["/v1/buildBetaDetails/detail"])

    def test_ignored_automatic_notification_update_is_a_failure(self):
        def api(endpoint, method="GET", body=None):
            return {"data": {"id": "detail", "attributes": {"autoNotifyEnabled": False}}}
        with self.assertRaises(RuntimeError):
            distribute.enable_auto_notify(api, "exact")

    def test_key_file_name_must_match_uploaders_expected_key_id(self):
        path = self.root / "wrong-name.p8"
        path.write_text("not a real private key")
        with patch.dict(os.environ, {"APPSTORE_CONNECT_API_KEY_PATH": str(path), "APPSTORE_CONNECT_API_KEY_ID": "KEY"}):
            with self.assertRaises(ValueError):
                distribute.key_path()
        correct = self.root / "AuthKey_KEY.p8"
        path.rename(correct)
        with patch.dict(os.environ, {"APPSTORE_CONNECT_API_KEY_PATH": str(correct), "APPSTORE_CONNECT_API_KEY_ID": "KEY"}):
            self.assertEqual(distribute.key_path(), correct.resolve())

    def test_number_is_above_uploaded_builds_and_cloud_runs(self):
        self.assertEqual(distribute.next_build_number(["12", "20"], [31, 28]), 32)
        self.assertEqual(distribute.next_build_number([], []), 1)
        self.assertEqual(distribute.next_build_number(["20.2"], [18]), 21)

    def test_explicit_number_cannot_reuse_observed_number(self):
        self.assertEqual(distribute.next_build_number(["20"], [31], "50"), 50)
        for value in ["31", "0", "1.2", "oops", "-5"]:
            with self.subTest(value=value), self.assertRaises(ValueError):
                distribute.next_build_number(["20"], [31], value)

    def test_manifest_accepts_matching_artifact_and_verification(self):
        self.assertEqual(distribute.load_manifest(self.path)["sha"], "a" * 40)

    def test_modified_artifact_is_rejected(self):
        self.ipa.write_bytes(b"changed")
        with self.assertRaises(ValueError):
            distribute.load_manifest(self.path)

    def test_changed_archive_or_evidence_is_rejected(self):
        for filename in ["FitnessTimer.xcarchive/Info.plist", "source.tar", "verification.log"]:
            path = self.root / filename
            previous = path.read_bytes()
            path.write_bytes(b"changed evidence")
            with self.subTest(filename=filename), self.assertRaises(ValueError):
                distribute.load_manifest(self.path)
            path.write_bytes(previous)

    def test_unverified_or_wrong_revision_manifest_is_rejected(self):
        for field, value in [("verification_log_sha256", None), ("sha", "b" * 39),
                             ("team", "OTHER"), ("app_id", "OTHER")]:
            with self.subTest(field=field):
                changed = dict(self.manifest, **{field: value})
                self.path.write_text(json.dumps(changed))
                with self.assertRaises(ValueError):
                    distribute.load_manifest(self.path)

    def test_only_exact_processed_eligible_build_is_accepted(self):
        self.assertEqual(distribute.checked_build(build(), self.manifest)["id"], "exact")
        for changes in [{"number": "43"}, {"version": "2.0.0"}, {"app": "other"},
                        {"audience": "INTERNAL_ONLY"}, {"expired": True}]:
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                distribute.checked_build(build(**changes), self.manifest)
        for state in ["INVALID", "FAILED"]:
            with self.subTest(state=state), self.assertRaisesRegex(RuntimeError, "Apple rejected"):
                distribute.checked_build(build(state=state), self.manifest)
        self.assertIsNone(distribute.checked_build(build(state="PROCESSING"), self.manifest))

    def test_pending_registration_metadata_keeps_waiting(self):
        pending = build(state="PROCESSING")
        pending["data"]["relationships"]["preReleaseVersion"]["data"] = None
        self.assertIsNone(distribute.checked_build(pending, self.manifest))

    def test_bundle_versions_and_embedded_identities_must_match(self):
        phone = {"CFBundleIdentifier": "dev.aquilon.fitnesstimer", "CFBundleVersion": "42",
                 "CFBundleShortVersionString": "1.0.0"}
        watch = dict(phone, CFBundleIdentifier="dev.aquilon.fitnesstimer.watchkitapp",
                     WKCompanionAppBundleIdentifier="dev.aquilon.fitnesstimer")
        widget = dict(phone, CFBundleIdentifier="dev.aquilon.fitnesstimer.widgets")
        def bundles(watch_changes=None, widget_changes=None):
            return [(phone, "dev.aquilon.fitnesstimer"),
                    (dict(watch, **(watch_changes or {})), "dev.aquilon.fitnesstimer.watchkitapp"),
                    (dict(widget, **(widget_changes or {})), "dev.aquilon.fitnesstimer.widgets")]
        distribute.check_bundle_metadata(bundles(), "1.0.0", "42")
        mismatches = [{"CFBundleVersion": "41"}, {"CFBundleShortVersionString": "2.0.0"}]
        for changes in [*mismatches, {"WKCompanionAppBundleIdentifier": "wrong"}]:
            with self.subTest(watch=changes), self.assertRaises(ValueError):
                distribute.check_bundle_metadata(bundles(watch_changes=changes), "1.0.0", "42")
        for changes in [*mismatches, {"CFBundleIdentifier": "dev.aquilon.fitnesstimer.other"}]:
            with self.subTest(widget=changes), self.assertRaises(ValueError):
                distribute.check_bundle_metadata(bundles(widget_changes=changes), "1.0.0", "42")

    def test_app_must_embed_exactly_one_watch_app_and_one_extension(self):
        app = self.root / "FitnessTimer.app"
        (app / "Watch" / "FitnessTimerWatch.app").mkdir(parents=True)
        (app / "PlugIns").mkdir()
        with self.assertRaisesRegex(ValueError, "extension"):
            distribute.embedded_bundles(app)
        (app / "PlugIns" / "FitnessTimerWidgets.appex").mkdir()
        self.assertEqual(distribute.embedded_bundles(app), (app / "Watch" / "FitnessTimerWatch.app",
                                                            app / "PlugIns" / "FitnessTimerWidgets.appex"))
        (app / "PlugIns" / "Other.appex").mkdir()
        with self.assertRaisesRegex(ValueError, "extension"):
            distribute.embedded_bundles(app)

    def test_export_is_eligible_and_does_not_rewrite_number(self):
        options = distribute.export_options()
        self.assertEqual(options["method"], "app-store-connect")
        self.assertEqual(options["destination"], "export")
        self.assertFalse(options["testFlightInternalTestingOnly"])
        self.assertFalse(options["manageAppVersionAndBuildNumber"])
        self.assertEqual(options["teamID"], "ZHKQWG3G6W")

    def test_dirty_checkout_cannot_be_distributed(self):
        with patch.object(distribute, "output", return_value=" M FitnessTimer/App.swift\n"):
            with self.assertRaises(ValueError):
                distribute.clean_revision(self.root)

    def test_internal_delivery_requires_actual_beta_testing_state(self):
        calls = []
        def api(path):
            calls.append(path)
            return {"data": {"attributes": {"internalBuildState": "IN_BETA_TESTING"}}}
        distribute.wait_internal(api, "exact", 1)
        self.assertEqual(calls, ["/v1/builds/exact/buildBetaDetail"])
        with self.assertRaisesRegex(TimeoutError, "resume the same manifest"):
            distribute.wait_internal(lambda p: {"data": {"attributes": {"internalBuildState": "PROCESSING"}}}, "exact", 0)

    def test_internal_blockers_fail_without_waiting(self):
        for state in ["PROCESSING_EXCEPTION", "MISSING_EXPORT_COMPLIANCE", "EXPIRED"]:
            with self.subTest(state=state), self.assertRaises(ValueError):
                distribute.wait_internal(lambda p: {"data": {"attributes": {"internalBuildState": state}}}, "exact", 0)

    def test_rejected_external_review_requires_resolution_before_delivery(self):
        self.manifest.update({"build_id": "exact", "internal_delivered": True})
        self.save()
        def api(path):
            if path.startswith("/v1/builds/exact?"):
                return build()
            if path.endswith("/betaAppReviewSubmission"):
                return {"data": {"id": "rejected", "attributes": {"betaReviewState": "REJECTED"}}}
            self.fail("Rejected review must not change group delivery")
        with self.assertRaises(ValueError):
            distribute.promote(self.path, api, "external", 1)

    def test_exact_build_id_is_hydrated_on_resume(self):
        self.manifest["build_id"] = "exact"
        calls = []
        def api(path):
            calls.append(path)
            return build()
        result = distribute.resolve_build(api, self.manifest, 1)
        self.assertEqual(result["id"], "exact")
        self.assertEqual(calls, ["/v1/builds/exact?include=app,preReleaseVersion"])

    def test_registration_placeholder_keeps_waiting_but_auth_failure_does_not(self):
        from submit_release import AppStoreAPIError
        self.manifest["build_id"] = "exact"
        with self.assertRaisesRegex(TimeoutError, "resume with the same manifest"):
            distribute.resolve_build(lambda p: (_ for _ in ()).throw(AppStoreAPIError(404, "registering")), self.manifest, 0)
        with self.assertRaises(AppStoreAPIError):
            distribute.resolve_build(lambda p: (_ for _ in ()).throw(AppStoreAPIError(403, "denied")), self.manifest, 1)

    def test_ambiguous_build_number_is_rejected(self):
        def api(path):
            return {"data": [{"id": "one"}, {"id": "two"}]}
        with self.assertRaises(ValueError):
            distribute.resolve_build(api, self.manifest, 1)

    def test_unknown_upload_outcome_does_not_trigger_duplicate_upload(self):
        self.manifest["upload_attempted"] = True
        self.save()
        with patch.object(distribute, "resolve_build", side_effect=TimeoutError("pending")), \
                patch.object(distribute, "run") as run:
            with self.assertRaises(TimeoutError):
                distribute.upload(self.path, lambda *a: None, self.root / "AuthKey.p8", 1)
            run.assert_not_called()

    def test_unconfirmed_upload_cannot_adopt_another_producers_matching_number(self):
        self.manifest["upload_attempted"] = True
        self.save()
        calls = []
        def api(path, *args):
            calls.append(path)
            if path.startswith("/v1/builds?"):
                return {"data": [{"id": "other-producer"}]}
            if path.startswith("/v1/builds/other-producer?"):
                return build(identifier="other-producer")
            self.fail("An unconfirmed upload must never change tester notes or delivery")
        with self.assertRaises(TimeoutError):
            distribute.upload(self.path, api, self.root / "AuthKey.p8", 1)
        self.assertEqual(calls, [])

    def test_build_not_present_before_upload_is_not_adopted(self):
        def api(path):
            return {"data": [{"id": "unrelated"}]}
        with patch.object(distribute, "run") as run:
            with self.assertRaises(ValueError):
                distribute.upload(self.path, api, self.root / "AuthKey.p8", 1)
            run.assert_not_called()

    def test_archive_hash_changes_when_bundle_contents_change(self):
        archive = self.root / "different.xcarchive"
        archive.mkdir()
        info = archive / "Info.plist"
        info.write_bytes(b"first")
        original = distribute.directory_digest(archive)
        info.write_bytes(b"different")
        self.assertNotEqual(distribute.directory_digest(archive), original)

    def test_verification_cannot_change_the_archived_source(self):
        source = self.root / "source"
        source.mkdir()
        path = source / "App.swift"
        path.write_bytes(b"committed source")
        archive = self.root / "source.tar"
        with tarfile.open(archive, "w") as package:
            package.add(path, arcname="App.swift")
        distribute.check_snapshot(source, archive)
        path.write_bytes(b"changed during verification")
        with self.assertRaises(ValueError):
            distribute.check_snapshot(source, archive)

    def test_external_promotion_handles_missing_review_and_verifies_group(self):
        from submit_release import AppStoreAPIError
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            ipa = root / "FitnessTimer.ipa"
            ipa.write_bytes(b"ipa")
            m = {"schema": 1, "sha": "a" * 40, "app_id": "6828951924", "team": "ZHKQWG3G6W",
                 "version": "1.0.0", "build_number": "42", "ipa": ipa.name,
                 "ipa_sha256": hashlib.sha256(ipa.read_bytes()).hexdigest(),
                 "build_id": "exact", "internal_delivered": True}
            attach_artifacts(root, m)
            path = root / "manifest.json"
            path.write_text(json.dumps(m))
            submitted = False
            assigned = set()
            def api(endpoint, method="GET", body=None):
                nonlocal submitted, assigned
                if endpoint.startswith("/v1/builds/exact?"):
                    return build()
                if endpoint.endswith("/betaAppReviewSubmission"):
                    if not submitted:
                        raise AppStoreAPIError(404, "No review yet")
                    return {"data": {"id": "review", "attributes": {"betaReviewState": "WAITING_FOR_REVIEW"}}}
                if endpoint == "/v1/betaAppReviewSubmissions":
                    self.assertEqual(body["data"]["relationships"]["build"]["data"]["id"], "exact")
                    submitted = True
                    return {"data": {"id": "review"}}
                if endpoint.endswith("/buildBetaDetail"):
                    return {"data": {"id": "detail", "attributes": {"autoNotifyEnabled": True}}}
                if endpoint.endswith("/betaGroups?limit=200"):
                    return {"data": [{"id": "external", "attributes": {"name": "External Testers"}},
                                     {"id": "internal", "attributes": {"name": "Internal Testers"}}]}
                if endpoint in ["/v1/betaGroups/external/relationships/builds", "/v1/betaGroups/internal/relationships/builds"]:
                    identifier = endpoint.split("/")[3]
                    if method == "POST":
                        assigned.add(identifier)
                    return {"data": [{"id": "exact"}] if identifier in assigned else []}
                self.fail("Unexpected API call: " + endpoint)
            distribute.promote(path, api, "external", 1)
            self.assertTrue(submitted)
            self.assertEqual(assigned, {"internal", "external"})

    def test_a_group_with_every_build_needs_no_assignment(self):
        # App Store Connect refuses to add a build to a group that already gets every build (HTTP 422).
        calls = []
        def api(endpoint, method="GET", body=None):
            calls.append((method, endpoint))
            if endpoint.endswith("/betaGroups?limit=200"):
                return {"data": [{"id": "internal",
                                  "attributes": {"name": "Internal Testers", "hasAccessToAllBuilds": True}}]}
            self.fail("Unexpected API call: " + method + " " + endpoint)
        distribute.add_to_group(api, "exact", "Internal Testers")
        self.assertEqual(calls, [("GET", "/v1/apps/6828951924/betaGroups?limit=200")])


if __name__ == "__main__":
    unittest.main()
