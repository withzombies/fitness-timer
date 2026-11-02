#!/usr/bin/env python3
"""Submit the exact successful release-tag Cloud build; Apple controls approval."""
import argparse
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request

API_ROOT = "https://api.appstoreconnect.apple.com"
APP_ID = "6828951924"
WORKFLOW_ID = "de17d97c-861e-4bfb-a4cb-8223dad0baa6"


def release_version(tag):
    if not re.fullmatch(r"release-[0-9]+(?:\.[0-9]+){0,2}", tag):
        raise ValueError("Use a release-<numeric marketing version> tag, for example release-1.2.3")
    return tag.removeprefix("release-")


def matching_run(runs, sha):
    matches = [r for r in runs if (r["attributes"].get("sourceCommit") or {}).get("commitSha") == sha]
    return max(matches, key=lambda r: r["attributes"]["number"], default=None)


def cloud_succeeded(run):
    attrs = run["attributes"]
    if attrs["executionProgress"] != "COMPLETE":
        return False
    if attrs["completionStatus"] != "SUCCEEDED":
        raise RuntimeError("Release Cloud workflow did not pass: " + str(attrs["completionStatus"]))
    return True


def build_ready(build):
    attrs = build["attributes"]
    if attrs["processingState"] in ("FAILED", "INVALID"):
        raise RuntimeError("Apple rejected build processing: " + attrs["processingState"])
    return attrs["processingState"] == "VALID" and attrs.get("buildAudienceType") == "APP_STORE_ELIGIBLE"


def wait_until(check, deadline, message, now=time.monotonic, sleep=time.sleep):
    while True:
        value = check()
        if value:
            return value
        if now() >= deadline:
            raise TimeoutError(message)
        sleep(min(30, max(0, deadline - now())))


def relation(kind, identifier):
    return {"data": {"type": kind, "id": identifier}}


def submit_for_review(api, app_id, version_string, build_id):
    versions = api(f"/v1/apps/{app_id}/appStoreVersions")["data"]
    matching = [v for v in versions if v["attributes"]["versionString"] == version_string
                and v["attributes"]["platform"] == "IOS"]
    if len(matching) != 1:
        raise RuntimeError(f"Prepare App Store metadata for iOS version {version_string} before tagging")
    version = matching[0]
    version_id = version["id"]
    state = version["attributes"]["appStoreState"]
    submitted = {"WAITING_FOR_REVIEW", "IN_REVIEW", "PENDING_DEVELOPER_RELEASE", "PENDING_APPLE_RELEASE",
                 "READY_FOR_SALE", "READY_FOR_DISTRIBUTION", "PROCESSING_FOR_DISTRIBUTION"}
    if state in submitted:
        existing = api(f"/v1/appStoreVersions/{version_id}/relationships/build")["data"]
        if not existing or existing["id"] != build_id:
            raise RuntimeError("App Store version already submitted with a different build")
        return "already submitted"
    if state not in {"PREPARE_FOR_SUBMISSION", "READY_FOR_REVIEW", "DEVELOPER_REJECTED"}:
        raise RuntimeError(f"Resolve App Store version state {state} before retrying release")

    # Reuse only a draft containing exactly this version. Never submit unrelated items.
    submissions = api(f"/v1/apps/{app_id}/reviewSubmissions")["data"]
    draft_id = None
    item_exists = False
    for submission in submissions:
        if submission["attributes"]["state"] != "READY_FOR_REVIEW":
            continue
        items = api(f"/v1/reviewSubmissions/{submission['id']}/items")["data"]
        item_version = (items[0].get("relationships", {}).get("appStoreVersion", {}).get("data")
                        if items else None)
        if items and (len(items) != 1 or not item_version or item_version["id"] != version_id):
            raise RuntimeError("An unrelated draft review submission exists; resolve it before releasing")
        if draft_id:
            raise RuntimeError("Multiple draft review submissions exist; resolve them before releasing")
        draft_id = submission["id"]
        item_exists = bool(items)

    api(f"/v1/appStoreVersions/{version_id}", "PATCH", {"data": {
        "type": "appStoreVersions", "id": version_id,
        "attributes": {"releaseType": "AFTER_APPROVAL"},
        "relationships": {"build": relation("builds", build_id)}}})
    if not draft_id:
        draft_id = api("/v1/reviewSubmissions", "POST", {"data": {
            "type": "reviewSubmissions", "attributes": {"platform": "IOS"},
            "relationships": {"app": relation("apps", app_id)}}})["data"]["id"]
    if not item_exists:
        api("/v1/reviewSubmissionItems", "POST", {"data": {
            "type": "reviewSubmissionItems", "relationships": {
                "reviewSubmission": relation("reviewSubmissions", draft_id),
                "appStoreVersion": relation("appStoreVersions", version_id)}}})
    api(f"/v1/reviewSubmissions/{draft_id}", "PATCH", {"data": {
        "type": "reviewSubmissions", "id": draft_id, "attributes": {"submitted": True}}})
    return draft_id


class AppStoreAPIError(RuntimeError):
    def __init__(self, status, message):
        self.status = status
        super().__init__(f"App Store Connect HTTP {status}: {message}")


def get_or_none(api, path):
    """Return None when Apple has not registered the resource yet (HTTP 404)."""
    try:
        return api(path)
    except AppStoreAPIError as error:
        if error.status == 404:
            return None
        raise


class AppStoreAPI:
    def __init__(self, issuer, key_id, private_key):
        self.issuer = issuer
        self.key_id = key_id
        self.private_key = private_key

    def __call__(self, path, method="GET", body=None):
        import jwt  # Import only when making authenticated requests.
        issued = int(time.time())
        token = jwt.encode({"iss": self.issuer, "iat": issued, "exp": issued + 600,
                            "aud": "appstoreconnect-v1"}, self.private_key, algorithm="ES256",
                           headers={"kid": self.key_id})
        if path.startswith(API_ROOT + "/"):
            path = path[len(API_ROOT):]
        if not path.startswith("/v1/") or "\n" in path:
            raise ValueError("Unexpected App Store Connect endpoint")
        request = urllib.request.Request(API_ROOT + path, method=method,
            headers={"Authorization": "Bearer " + token, "Content-Type": "application/json"},
            data=json.dumps(body).encode() if body is not None else None)
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                if response.status == 204:
                    return {}
                result = json.load(response)
        except urllib.error.HTTPError as error:
            try:
                details = json.loads(error.read()).get("errors", [])
                message = "; ".join(e.get("detail", e.get("title", "API request failed")) for e in details)
            except ValueError:
                # Gateways answer with HTML; keep the status so callers such as get_or_none still work.
                message = error.reason
            raise AppStoreAPIError(error.code, message) from None
        next_page = result.get("links", {}).get("next")
        if method == "GET" and next_page:
            # Pagination stays on Apple's origin; never forward credentials to arbitrary links.
            if not next_page.startswith(API_ROOT + "/v1/"):
                raise ValueError("Unexpected pagination origin")
            result["data"] += self(next_page)["data"]
        return result


def release_candidate(result, version):
    builds = [b for b in result["data"] if (b.get("relationships", {}).get(
        "app", {}).get("data") or {}).get("id") == APP_ID]
    if not builds:
        return None
    if len(builds) != 1:
        raise RuntimeError("Release Cloud run has multiple iOS builds; refuse ambiguous selection")
    build = builds[0]
    if not build_ready(build):
        return None
    prerelease = build["relationships"].get("preReleaseVersion", {}).get("data")
    versions = {v["id"]: v["attributes"]["version"] for v in result.get("included", [])
                if v["type"] == "preReleaseVersions"}
    marketing_version = versions.get(prerelease["id"]) if prerelease else None
    if not marketing_version:
        return None
    if marketing_version != version:
        raise RuntimeError("Release tag version does not match the uploaded marketing version")
    return build


def release_build(api, sha, version, deadline):
    def check():
        runs = api(f"/v1/ciWorkflows/{WORKFLOW_ID}/buildRuns?limit=200")["data"]
        run = matching_run(runs, sha)
        if not run or not cloud_succeeded(run):
            return None
        linked = api(f"/v1/ciBuildRuns/{run['id']}/builds?include=app,preReleaseVersion")
        result = {"data": [], "included": []}
        # Cloud's related-build endpoint can retain empty upload placeholders.
        # Hydrate those exact IDs; never fall back to an app's latest global build.
        for build in linked["data"]:
            hydrated = get_or_none(api, f"/v1/builds/{build['id']}?include=app,preReleaseVersion")
            if hydrated is None:
                return None  # The exact Cloud-linked upload may not be registered yet.
            result["data"].append(hydrated["data"])
            result["included"].extend(hydrated.get("included", []))
        return release_candidate(result, version)
    return wait_until(check, deadline,
                      "Timed out waiting for the release Cloud run and its processed App Store eligible build")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tag", required=True)
    parser.add_argument("--sha", required=True)
    parser.add_argument("--timeout-seconds", type=int, default=5400)
    parser.add_argument("--check", action="store_true", help="Verify exact build without submitting for review")
    args = parser.parse_args()
    version = release_version(args.tag)
    if not re.fullmatch(r"[0-9a-f]{40}", args.sha) or not 1 <= args.timeout_seconds <= 6600:
        parser.error("Require full lowercase commit SHA and timeout between 1 and 6600 seconds")
    api = AppStoreAPI(os.environ["APPSTORE_CONNECT_ISSUER_ID"], os.environ["APPSTORE_CONNECT_API_KEY_ID"],
                      os.environ["APPSTORE_CONNECT_API_KEY"])
    build = release_build(api, args.sha, version, time.monotonic() + args.timeout_seconds)
    print(f"Verified successful release Cloud build {build['id']} for {args.tag} at {args.sha}", flush=True)
    if not args.check:
        result = submit_for_review(api, APP_ID, version, build["id"])
        print(f"App Review submission: {result}. Release is automatic after Apple approval.")


if __name__ == "__main__":
    try:
        main()
    except (KeyError, ValueError, RuntimeError, TimeoutError) as error:
        print(str(error), file=sys.stderr)
        sys.exit(1)
