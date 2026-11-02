#!/usr/bin/env python3
"""Build locally, upload to Internal TestFlight, then explicitly promote the exact build."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import plistlib
import re
import subprocess
import sys
import tarfile
import tempfile
import time
from urllib.parse import urlencode
import zipfile

from submit_release import AppStoreAPI, AppStoreAPIError, APP_ID, submit_for_review

TEAM = "ZHKQWG3G6W"
BUNDLE = "dev.aquilon.fitnesstimer"
PRODUCT = "45bac407-b8af-4ddf-bdda-b4a792a3ba99"
ROOT = Path(__file__).resolve().parents[1]


def output(command, cwd=None):
    return subprocess.check_output(command, cwd=cwd, text=True).strip()


def run(command, cwd=None, log=None, env=None):
    if log is None:
        subprocess.run(command, cwd=cwd, env=env, check=True)
    else:
        with Path(log).open("a") as stream:
            result = subprocess.run(command, cwd=cwd, env=env, stdout=stream, stderr=subprocess.STDOUT)
        if result.returncode:
            raise RuntimeError(f"{command[0]} failed ({result.returncode}); inspect {log}")


def save(path, data):
    path = Path(path)
    temporary = path.with_suffix(".tmp")
    temporary.write_text(json.dumps(data, indent=2) + "\n")
    temporary.replace(path)


def digest(path):
    with Path(path).open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest() if hasattr(hashlib, "file_digest") else hashlib.sha256(stream.read()).hexdigest()


def directory_digest(root):
    result = hashlib.sha256()
    for path in sorted(Path(root).rglob("*")):
        if path.is_file():
            result.update(str(path.relative_to(root)).encode() + b"\0")
            result.update(bytes.fromhex(digest(path)))
    return result.hexdigest()


def check_snapshot(source, archive):
    with tarfile.open(archive) as package:
        for member in package.getmembers():
            if member.isfile() and (source / member.name).read_bytes() != package.extractfile(member).read():
                raise ValueError("Verification changed committed source: " + member.name)


def clean_revision(root):
    if output(["git", "status", "--porcelain", "--untracked-files=normal"], cwd=root):
        raise ValueError("Commit or move outstanding changes before building a distributable revision")
    return output(["git", "rev-parse", "HEAD"], cwd=root)


def next_build_number(uploaded, cloud, explicit=None):
    highest = max([int(str(n).split(".")[0]) for n in [*uploaded, *cloud] if re.fullmatch(r"[0-9]+(?:\.[0-9]+){0,2}", str(n))], default=0)
    if explicit is not None:
        if not re.fullmatch(r"[1-9][0-9]*", str(explicit)) or int(explicit) <= highest:
            raise ValueError(f"Build number must be an integer greater than {highest}")
        return int(explicit)
    return highest + 1


def load_manifest(path):
    path = Path(path).resolve()
    m = json.loads(path.read_text())
    verification = m.get("verification", {})
    if (m.get("schema") != 1 or m.get("app_id") != APP_ID or m.get("team") != TEAM
            or not re.fullmatch(r"[0-9a-f]{40}", m.get("sha", ""))
            or not verification.get("passed") or verification.get("sha") != m["sha"]
            or not m.get("bundle_verified") or not re.fullmatch(r"[1-9][0-9]*", m.get("build_number", ""))
            or not re.fullmatch(r"[0-9]+(?:\.[0-9]+){0,2}", m.get("version", ""))):
        raise ValueError("Manifest does not identify a verified Aquilon build of the recorded revision")
    ipa = (path.parent / m["ipa"]).resolve()
    if not ipa.is_relative_to(path.parent) or digest(ipa) != m["ipa_sha256"]:
        raise ValueError("Exported artifact differs from the verified manifest")
    archive = (path.parent / m["archive"]).resolve()
    if not archive.is_relative_to(path.parent) or directory_digest(archive) != m["archive_sha256"]:
        raise ValueError("Archive differs from the verified manifest")
    if digest(path.parent / "source.tar") != m["source_tar_sha256"] or digest(path.parent / "verification.log") != verification["log_sha256"]:
        raise ValueError("Source or verification evidence differs from the manifest")
    return m


def checked_build(result, manifest):
    b = result["data"]
    a = b["attributes"]
    r = b["relationships"]
    prerelease = (r.get("preReleaseVersion") or {}).get("data")
    app = (r.get("app") or {}).get("data")
    if not prerelease or not app or not a.get("version"):
        if a.get("processingState") in {"PROCESSING", None}:
            return None
        raise ValueError("Apple build has incomplete identity metadata")
    version_id = prerelease["id"]
    versions = {i["id"]: i["attributes"]["version"] for i in result.get("included", []) if i["type"] == "preReleaseVersions"}
    if (r["app"]["data"]["id"] != APP_ID or a["version"] != manifest["build_number"]
            or versions.get(version_id) != manifest["version"]):
        raise ValueError("Apple build does not match the recorded app, marketing version and build number")
    if a.get("expired"):
        raise ValueError("Apple build has expired; upload a new verified build")
    if a["processingState"] in ("FAILED", "INVALID"):
        raise ValueError("Apple rejected processing: " + a["processingState"])
    if a.get("buildAudienceType") not in (None, "APP_STORE_ELIGIBLE"):
        raise ValueError("Build is not App Store eligible")
    return b if a["processingState"] == "VALID" and a.get("buildAudienceType") == "APP_STORE_ELIGIBLE" else None


def check_bundle_metadata(phone, watch, version, number):
    for info, bundle in [(phone, BUNDLE), (watch, BUNDLE + ".watchkitapp")]:
        if (info.get("CFBundleIdentifier") != bundle or info.get("CFBundleVersion") != number
                or info.get("CFBundleShortVersionString") != version):
            raise ValueError("Phone/watch bundle identity or versions do not match")
    if watch.get("WKCompanionAppBundleIdentifier") != BUNDLE:
        raise ValueError("Embedded watch companion is unrelated to the phone app")


def inspect_app(app, version, number):
    watches = list((app / "Watch").glob("*.app"))
    if len(watches) != 1:
        raise ValueError("Expected exactly one embedded watch app")
    watch = watches[0]
    check_bundle_metadata(plistlib.loads((app / "Info.plist").read_bytes()),
                          plistlib.loads((watch / "Info.plist").read_bytes()), version, number)
    for bundle in [app, watch]:
        run(["codesign", "--verify", "--deep", "--strict", str(bundle)])
        profile = plistlib.loads(subprocess.check_output(["security", "cms", "-D", "-i", str(bundle / "embedded.mobileprovision")]))
        entitlements = plistlib.loads(subprocess.check_output(["codesign", "-d", "--entitlements", ":-", str(bundle)], stderr=subprocess.DEVNULL))
        if TEAM not in profile["TeamIdentifier"] or entitlements.get("com.apple.developer.team-identifier") != TEAM:
            raise ValueError("Wrong signing team")
        if entitlements.get("get-task-allow") or profile["Entitlements"].get("get-task-allow"):
            raise ValueError("Export is development signed")
        if entitlements.get("application-identifier") != TEAM + "." + plistlib.loads((bundle / "Info.plist").read_bytes())["CFBundleIdentifier"]:
            raise ValueError("Unexpected signed application identity")
        for resource in ["Assets.car", "PrivacyInfo.xcprivacy"]:
            if not (bundle / resource).is_file():
                raise ValueError("Missing resource: " + str(bundle / resource))
        if not list(bundle.rglob("*.ttf")) or not list(bundle.rglob("*.wav")):
            raise ValueError("Missing bundled fonts or sounds")


def export_options():
    return {"method": "app-store-connect", "destination": "export", "teamID": TEAM,
            "signingStyle": "automatic", "manageAppVersionAndBuildNumber": False,
            "testFlightInternalTestingOnly": False, "uploadSymbols": True}


def key_path():
    explicit = os.environ.get("APPSTORE_CONNECT_API_KEY_PATH")
    if explicit:
        path = Path(explicit).expanduser().resolve()
    else:
        name = "AuthKey_" + os.environ["APPSTORE_CONNECT_API_KEY_ID"] + ".p8"
        candidates = list((Path.home() / ".appstoreconnect").rglob(name))
        if len(candidates) != 1:
            raise ValueError("Set APPSTORE_CONNECT_API_KEY_PATH to the existing private key file")
        path = candidates[0]
    if not path.is_file() or path.name != "AuthKey_" + os.environ["APPSTORE_CONNECT_API_KEY_ID"] + ".p8":
        raise ValueError("Use the existing private key file named AuthKey_<key ID>.p8")
    return path


def api_client(path):
    return AppStoreAPI(private_key=path.read_text())


def signing_arguments(path):
    return ["-allowProvisioningUpdates", "-authenticationKeyPath", str(path), "-authenticationKeyID",
            os.environ["APPSTORE_CONNECT_API_KEY_ID"], "-authenticationKeyIssuerID", os.environ["APPSTORE_CONNECT_ISSUER_ID"]]


def build_local(api, key, explicit=None):
    sha = clean_revision(ROOT)
    if "Xcode 27.2\n" not in output(["xcodebuild", "-version"]):
        raise ValueError("Select installed Xcode27.2 before distribution")
    builds = api(f"/v1/apps/{APP_ID}/builds?limit=200")["data"]
    runs = api(f"/v1/ciProducts/{PRODUCT}/buildRuns?limit=200")["data"]
    number = str(next_build_number([b["attributes"]["version"] for b in builds],
                                  [r["attributes"]["number"] for r in runs], explicit))
    work = ROOT / ".build" / "distribution" / (sha[:12] + "-" + number)
    work.mkdir(parents=True, exist_ok=False)
    source = work / "source"
    source.mkdir()
    run(["git", "archive", "--format=tar", "--output=" + str(work / "source.tar"), sha], cwd=ROOT)
    with tarfile.open(work / "source.tar") as archive:
        archive.extractall(source)
    print("Verifying committed source " + sha, flush=True)
    run(["bash", "Scripts/verify.sh"], cwd=source, log=work / "verification.log")
    check_snapshot(source, work / "source.tar")
    verification = {"passed": True, "sha": sha, "log": "verification.log", "log_sha256": digest(work / "verification.log")}
    version = re.search(r"^MARKETING_VERSION = (.+)$", (source / "Configuration/Shared.xcconfig").read_text(), re.M).group(1).strip()
    archive = work / "FitnessTimer.xcarchive"
    common = ["xcodebuild", "-project", "FitnessTimer.xcodeproj", "-scheme", "FitnessTimer", "-configuration", "Release"]
    print("Archiving signed phone and watch build " + number, flush=True)
    run(common + ["-destination", "generic/platform=iOS", "-archivePath", str(archive),
                  "-derivedDataPath", str(work / "DerivedData"), "CURRENT_PROJECT_VERSION=" + number,
                  *signing_arguments(key), "archive"], cwd=source, log=work / "archive.log")
    archive_apps = list((archive / "Products/Applications").glob("*.app"))
    if len(archive_apps) != 1:
        raise ValueError("Archive has an unexpected application layout")
    archive_watch = list((archive_apps[0] / "Watch").glob("*.app"))
    if len(archive_watch) != 1:
        raise ValueError("Archive is missing its watch companion")
    check_bundle_metadata(plistlib.loads((archive_apps[0] / "Info.plist").read_bytes()),
                          plistlib.loads((archive_watch[0] / "Info.plist").read_bytes()), version, number)
    for app in [archive_apps[0], archive_watch[0]]:
        run(["codesign", "--verify", "--deep", "--strict", str(app)])
    options = work / "ExportOptions.plist"
    options.write_bytes(plistlib.dumps(export_options()))
    run(["xcodebuild", "-exportArchive", "-archivePath", str(archive), "-exportPath", str(work / "export"),
         "-exportOptionsPlist", str(options), *signing_arguments(key)], log=work / "export.log")
    ipas = list((work / "export").glob("*.ipa"))
    if len(ipas) != 1:
        raise ValueError("Expected one exported IPA")
    with tempfile.TemporaryDirectory(dir=work) as temp:
        with zipfile.ZipFile(ipas[0]) as package:
            package.extractall(temp)
        apps = list((Path(temp) / "Payload").glob("*.app"))
        if len(apps) != 1:
            raise ValueError("IPA has an unexpected application layout")
        inspect_app(apps[0], version, number)
    check_snapshot(source, work / "source.tar")
    manifest = {"schema": 1, "sha": sha, "app_id": APP_ID, "team": TEAM, "version": version,
                "build_number": number, "ipa": str(ipas[0].relative_to(work)), "ipa_sha256": digest(ipas[0]),
                "verification": verification, "bundle_verified": True,
                "archive": "FitnessTimer.xcarchive", "archive_sha256": directory_digest(archive),
                "source_tar_sha256": digest(work / "source.tar")}
    save(work / "manifest.json", manifest)
    print("Verified distribution manifest: " + str(work / "manifest.json"), flush=True)
    return work / "manifest.json"


def build_query(m):
    return "/v1/builds?" + urlencode({"filter[app]": APP_ID, "filter[version]": m["build_number"], "limit": 200})


def resolve_build(api, m, timeout):
    deadline = time.monotonic() + timeout
    while True:
        identifier = m.get("build_id")
        if not identifier:
            candidates = api(build_query(m))["data"]
            if len(candidates) > 1:
                raise ValueError("Ambiguous build number; refuse unrelated build selection")
            identifier = candidates[0]["id"] if candidates else None
        if identifier:
            try:
                result = checked_build(api(f"/v1/builds/{identifier}?include=app,preReleaseVersion"), m)
            except AppStoreAPIError as error:
                if error.status != 404:
                    raise
                result = None
            if result:
                return result
        if time.monotonic() >= deadline:
            raise TimeoutError("Apple build is still pending; resume with the same manifest, without reuploading")
        time.sleep(min(30, max(0, deadline - time.monotonic())))


def group(api, name):
    matches = [g for g in api(f"/v1/apps/{APP_ID}/betaGroups?limit=200")["data"] if g["attributes"]["name"] == name]
    if len(matches) != 1:
        raise ValueError("Expected exactly one existing tester group: " + name)
    return matches[0]


def add_to_group(api, build_id, name):
    g = group(api, name)
    if g["attributes"].get("hasAccessToAllBuilds"):
        # The group already gets every build, and App Store Connect refuses to add one to it (HTTP 422).
        return
    path = f"/v1/betaGroups/{g['id']}/relationships/builds"
    if build_id not in {b["id"] for b in api(path)["data"]}:
        api(path, "POST", {"data": [{"type": "builds", "id": build_id}]})
    if build_id not in {b["id"] for b in api(path)["data"]}:
        raise RuntimeError("Apple did not confirm group membership")


def tester_notes(api, identifier):
    notes = (ROOT / "TestFlight/WhatToTest.en-US.txt").read_text().strip()
    entries = api(f"/v1/builds/{identifier}/betaBuildLocalizations")["data"]
    existing = next((x for x in entries if x["attributes"]["locale"] == "en-US"), None)
    if existing:
        api("/v1/betaBuildLocalizations/" + existing["id"], "PATCH", {"data": {"type": "betaBuildLocalizations",
            "id": existing["id"], "attributes": {"whatsNew": notes}}})
    else:
        api("/v1/betaBuildLocalizations", "POST", {"data": {"type": "betaBuildLocalizations",
            "attributes": {"locale": "en-US", "whatsNew": notes},
            "relationships": {"build": {"data": {"type": "builds", "id": identifier}}}}})
    readback = api(f"/v1/builds/{identifier}/betaBuildLocalizations")["data"]
    if not any(x["attributes"]["locale"] == "en-US" and x["attributes"]["whatsNew"] == notes for x in readback):
        raise RuntimeError("Tester notes were not saved")


def wait_internal(api, identifier, timeout):
    deadline = time.monotonic() + timeout
    while True:
        details = api(f"/v1/builds/{identifier}/buildBetaDetail")["data"]
        state = details["attributes"]["internalBuildState"]
        if state == "IN_BETA_TESTING":
            return
        if state in {"PROCESSING_EXCEPTION", "MISSING_EXPORT_COMPLIANCE", "EXPIRED"}:
            raise ValueError("Resolve Internal TestFlight status before retrying: " + state)
        if time.monotonic() >= deadline:
            raise TimeoutError("Internal TestFlight is not available yet (" + state + "); resume the same manifest")
        time.sleep(min(30, max(0, deadline - time.monotonic())))


def enable_auto_notify(api, identifier):
    path = f"/v1/builds/{identifier}/buildBetaDetail"
    detail = api(path)["data"]
    if not detail["attributes"]["autoNotifyEnabled"]:
        api("/v1/buildBetaDetails/" + detail["id"], "PATCH", {"data": {
            "type": "buildBetaDetails", "id": detail["id"], "attributes": {"autoNotifyEnabled": True}}})
    if api(path)["data"]["attributes"]["autoNotifyEnabled"] is not True:
        raise RuntimeError("Apple did not enable automatic tester notification")


def upload(path, api, key, timeout):
    path = Path(path).resolve()
    m = load_manifest(path)
    if not m.get("upload_attempted"):
        if api(build_query(m))["data"]:
            raise ValueError("Build number is already occupied; create a new verified archive")
        env = dict(os.environ, API_PRIVATE_KEYS_DIR=str(key.parent))
        auth = ["--api-key", os.environ["APPSTORE_CONNECT_API_KEY_ID"], "--api-issuer", os.environ["APPSTORE_CONNECT_ISSUER_ID"]]
        ipa = str(path.parent / m["ipa"])
        run(["xcrun", "altool", "--validate-app", ipa, *auth, "--output-format", "json"], env=env, log=path.parent / "validation.log")
        m["upload_attempted"] = True
        save(path, m)
        run(["xcrun", "altool", "--upload-package", ipa, *auth, "--output-format", "json"], env=env, log=path.parent / "upload.log")
        m["upload_succeeded"] = True
        m["delivery_log"] = "upload.log"
        m["delivery_log_sha256"] = digest(path.parent / "upload.log")
        save(path, m)
    if not m.get("upload_succeeded"):
        raise TimeoutError("Upload acceptance is unconfirmed; inspect upload.log and Apple delivery status before rebuilding. No build was adopted or reuploaded.")
    b = resolve_build(api, m, timeout)
    m["build_id"] = b["id"]
    save(path, m)
    enable_auto_notify(api, b["id"])
    tester_notes(api, b["id"])
    add_to_group(api, b["id"], "Internal Testers")
    wait_internal(api, b["id"], timeout)
    m["internal_delivered"] = True
    save(path, m)
    print(f"Internal TestFlight: {m['version']} ({m['build_number']}), Apple build {b['id']}", flush=True)
    print(f"Before Cloud delivery resumes, set its Next Build Number to at least {int(m['build_number']) + 1}.", flush=True)


def promote(path, api, destination, timeout):
    path = Path(path).resolve()
    m = load_manifest(path)
    if not m.get("build_id") or not m.get("internal_delivered"):
        raise ValueError("Upload and verify Internal TestFlight delivery before promotion")
    b = resolve_build(api, m, timeout)
    if destination == "external":
        try:
            details = api(f"/v1/builds/{b['id']}/betaAppReviewSubmission")["data"]
        except AppStoreAPIError as error:
            if error.status != 404:
                raise
            details = None
        if not details:
            api("/v1/betaAppReviewSubmissions", "POST", {"data": {"type": "betaAppReviewSubmissions",
                "relationships": {"build": {"data": {"type": "builds", "id": b["id"]}}}}})
        review = api(f"/v1/builds/{b['id']}/betaAppReviewSubmission")["data"]
        if not review:
            raise RuntimeError("Apple did not confirm Beta App Review submission")
        if review["attributes"]["betaReviewState"] not in {"WAITING_FOR_REVIEW", "IN_REVIEW", "APPROVED"}:
            raise ValueError("Resolve Beta App Review before external delivery: " + review["attributes"]["betaReviewState"])
        enable_auto_notify(api, b["id"])
        add_to_group(api, b["id"], "Internal Testers")
        add_to_group(api, b["id"], "External Testers")
        print("External TestFlight assigned; Apple Beta App Review and tester membership control availability.")
    else:
        print("App Review submission: " + submit_for_review(api, APP_ID, m["version"], b["id"]))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    build = sub.add_parser("build", help="Verify committed source and export a signed eligible IPA")
    build.add_argument("--build-number")
    for command in ["upload", "external", "app-store"]:
        p = sub.add_parser(command)
        p.add_argument("--manifest", type=Path, required=True)
        p.add_argument("--timeout-seconds", type=int, default=3600)
    args = parser.parse_args()
    key = key_path()
    api = api_client(key)
    if args.command == "build":
        build_local(api, key, args.build_number)
    else:
        if not 1 <= args.timeout_seconds <= 7200:
            parser.error("Timeout must be between1 and7200 seconds")
        if args.command == "upload":
            upload(args.manifest, api, key, args.timeout_seconds)
        else:
            promote(args.manifest, api, args.command, args.timeout_seconds)


if __name__ == "__main__":
    try:
        main()
    except (KeyError, ValueError, RuntimeError, TimeoutError, OSError) as error:
        print(str(error), file=sys.stderr)
        sys.exit(1)
