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
from typing import NamedTuple
from urllib.parse import urlencode
import zipfile

from submit_release import AppStoreAPI, APP_ID, build_ready, get_or_none, submit_for_review, wait_until

TEAM = "ZHKQWG3G6W"
BUNDLE = "dev.aquilon.fitnesstimer"
PRODUCT = "45bac407-b8af-4ddf-bdda-b4a792a3ba99"
ROOT = Path(__file__).resolve().parents[1]
NOTES = ROOT / "TestFlight/WhatToTest.en-US.txt"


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
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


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
    if (m.get("schema") != 1 or m.get("app_id") != APP_ID or m.get("team") != TEAM
            or not re.fullmatch(r"[0-9a-f]{40}", m.get("sha", ""))
            or not re.fullmatch(r"[1-9][0-9]*", m.get("build_number", ""))
            or not re.fullmatch(r"[0-9]+(?:\.[0-9]+){0,2}", m.get("version", ""))):
        raise ValueError("Manifest does not identify a verified Aquilon build of the recorded revision")
    ipa = (path.parent / m["ipa"]).resolve()
    if not ipa.is_relative_to(path.parent) or digest(ipa) != m["ipa_sha256"]:
        raise ValueError("Exported artifact differs from the verified manifest")
    archive = (path.parent / m["archive"]).resolve()
    if not archive.is_relative_to(path.parent) or directory_digest(archive) != m["archive_sha256"]:
        raise ValueError("Archive differs from the verified manifest")
    if digest(path.parent / "source.tar") != m["source_tar_sha256"] or digest(path.parent / "verification.log") != m.get("verification_log_sha256"):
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
    if a.get("buildAudienceType") not in (None, "APP_STORE_ELIGIBLE"):
        raise ValueError("Build is not App Store eligible")
    return b if build_ready(b) else None


def check_bundle_metadata(bundles, version, number):
    for info, bundle in bundles:
        if (info.get("CFBundleIdentifier") != bundle or info.get("CFBundleVersion") != number
                or info.get("CFBundleShortVersionString") != version):
            raise ValueError("Embedded bundle identity or versions do not match the phone app")
    watch = next(info for info, bundle in bundles if bundle == BUNDLE + ".watchkitapp")
    if watch.get("WKCompanionAppBundleIdentifier") != BUNDLE:
        raise ValueError("Embedded watch companion is unrelated to the phone app")


def embedded_bundles(app):
    watches = list((app / "Watch").glob("*.app"))
    if len(watches) != 1:
        raise ValueError("Expected exactly one embedded watch app")
    extensions = list((app / "PlugIns").glob("*.appex"))
    if len(extensions) != 1:
        raise ValueError("Expected exactly one embedded widget extension")
    return watches[0], extensions[0]


def inspect_app(app, version, number):
    watch, widgets = embedded_bundles(app)
    check_bundle_metadata([(plistlib.loads((bundle / "Info.plist").read_bytes()), identifier) for bundle, identifier in
                           [(app, BUNDLE), (watch, BUNDLE + ".watchkitapp"), (widgets, BUNDLE + ".widgets")]],
                          version, number)
    for bundle in [app, watch, widgets]:
        run(["codesign", "--verify", "--deep", "--strict", str(bundle)])
        profile = plistlib.loads(subprocess.check_output(["security", "cms", "-D", "-i", str(bundle / "embedded.mobileprovision")]))
        entitlements = plistlib.loads(subprocess.check_output(["codesign", "-d", "--entitlements", ":-", str(bundle)], stderr=subprocess.DEVNULL))
        if TEAM not in profile["TeamIdentifier"] or entitlements.get("com.apple.developer.team-identifier") != TEAM:
            raise ValueError("Wrong signing team")
        if entitlements.get("get-task-allow") or profile["Entitlements"].get("get-task-allow"):
            raise ValueError("Export is development signed")
        if entitlements.get("application-identifier") != TEAM + "." + plistlib.loads((bundle / "Info.plist").read_bytes())["CFBundleIdentifier"]:
            raise ValueError("Unexpected signed application identity")
    for bundle in [app, watch]:
        for resource in ["Assets.car", "PrivacyInfo.xcprivacy"]:
            if not (bundle / resource).is_file():
                raise ValueError("Missing resource: " + str(bundle / resource))
        if not list(bundle.rglob("*.ttf")) or not list(bundle.rglob("*.wav")):
            raise ValueError("Missing bundled fonts or sounds")


def export_options():
    return {"method": "app-store-connect", "destination": "export", "teamID": TEAM,
            "signingStyle": "automatic", "manageAppVersionAndBuildNumber": False,
            "testFlightInternalTestingOnly": False, "uploadSymbols": True}


class Credentials(NamedTuple):
    issuer: str
    key_id: str
    key: Path


def read_credentials():
    key_id = os.environ["APPSTORE_CONNECT_API_KEY_ID"]
    name = "AuthKey_" + key_id + ".p8"
    explicit = os.environ.get("APPSTORE_CONNECT_API_KEY_PATH")
    if explicit:
        path = Path(explicit).expanduser().resolve()
    else:
        candidates = list((Path.home() / ".appstoreconnect").rglob(name))
        if len(candidates) != 1:
            raise ValueError("Set APPSTORE_CONNECT_API_KEY_PATH to the existing private key file")
        path = candidates[0]
    if not path.is_file() or path.name != name:
        raise ValueError("Use the existing private key file named AuthKey_<key ID>.p8")
    return Credentials(os.environ["APPSTORE_CONNECT_ISSUER_ID"], key_id, path)


def signing_arguments(credentials):
    return ["-allowProvisioningUpdates", "-authenticationKeyPath", str(credentials.key), "-authenticationKeyID",
            credentials.key_id, "-authenticationKeyIssuerID", credentials.issuer]


def build_local(api, credentials, explicit=None):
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
    version = re.search(r"^MARKETING_VERSION = (.+)$", (source / "Configuration/Shared.xcconfig").read_text(), re.M).group(1).strip()
    archive = work / "FitnessTimer.xcarchive"
    common = ["xcodebuild", "-project", "FitnessTimer.xcodeproj", "-scheme", "FitnessTimer", "-configuration", "Release"]
    print("Archiving signed phone and watch build " + number, flush=True)
    run(common + ["-destination", "generic/platform=iOS", "-archivePath", str(archive),
                  "-derivedDataPath", str(work / "DerivedData"), "CURRENT_PROJECT_VERSION=" + number,
                  *signing_arguments(credentials), "archive"], cwd=source, log=work / "archive.log")
    options = work / "ExportOptions.plist"
    options.write_bytes(plistlib.dumps(export_options()))
    run(["xcodebuild", "-exportArchive", "-archivePath", str(archive), "-exportPath", str(work / "export"),
         "-exportOptionsPlist", str(options), *signing_arguments(credentials)], log=work / "export.log")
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
                "verification_log_sha256": digest(work / "verification.log"),
                "archive": "FitnessTimer.xcarchive", "archive_sha256": directory_digest(archive),
                "source_tar_sha256": digest(work / "source.tar")}
    save(work / "manifest.json", manifest)
    print("Verified distribution manifest: " + str(work / "manifest.json"), flush=True)
    return work / "manifest.json"


def build_query(m):
    return "/v1/builds?" + urlencode({"filter[app]": APP_ID, "filter[version]": m["build_number"], "limit": 200})


def resolve_build(api, m, timeout):
    def check():
        identifier = m.get("build_id")
        if not identifier:
            candidates = api(build_query(m))["data"]
            if len(candidates) > 1:
                raise ValueError("Ambiguous build number; refuse unrelated build selection")
            identifier = candidates[0]["id"] if candidates else None
        result = identifier and get_or_none(api, f"/v1/builds/{identifier}?include=app,preReleaseVersion")
        return checked_build(result, m) if result else None
    return wait_until(check, time.monotonic() + timeout,
                      "Apple build is still pending; resume with the same manifest, without reuploading")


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


def tester_notes(api, identifier, notes):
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
    def check():
        state = api(f"/v1/builds/{identifier}/buildBetaDetail")["data"]["attributes"]["internalBuildState"]
        if state in {"PROCESSING_EXCEPTION", "MISSING_EXPORT_COMPLIANCE", "EXPIRED"}:
            raise ValueError("Resolve Internal TestFlight status before retrying: " + state)
        return state == "IN_BETA_TESTING"
    wait_until(check, time.monotonic() + timeout, "Internal TestFlight is not available yet; resume the same manifest")


def enable_auto_notify(api, identifier):
    path = f"/v1/builds/{identifier}/buildBetaDetail"
    detail = api(path)["data"]
    if not detail["attributes"]["autoNotifyEnabled"]:
        api("/v1/buildBetaDetails/" + detail["id"], "PATCH", {"data": {
            "type": "buildBetaDetails", "id": detail["id"], "attributes": {"autoNotifyEnabled": True}}})
    if api(path)["data"]["attributes"]["autoNotifyEnabled"] is not True:
        raise RuntimeError("Apple did not enable automatic tester notification")


def upload(path, api, credentials, timeout):
    path = Path(path).resolve()
    m = load_manifest(path)
    if not m.get("upload_attempted"):
        if api(build_query(m))["data"]:
            raise ValueError("Build number is already occupied; create a new verified archive")
        env = dict(os.environ, API_PRIVATE_KEYS_DIR=str(credentials.key.parent))
        auth = ["--api-key", credentials.key_id, "--api-issuer", credentials.issuer]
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
    tester_notes(api, b["id"], NOTES.read_text().strip())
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
        if not (get_or_none(api, f"/v1/builds/{b['id']}/betaAppReviewSubmission") or {}).get("data"):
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


def timeout_seconds(text):
    """Refuse an out-of-range wait while parsing, before any credentials are read."""
    value = int(text)
    if not 1 <= value <= 7200:
        raise argparse.ArgumentTypeError("Timeout must be between 1 and 7200 seconds")
    return value


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    build = sub.add_parser("build", help="Verify committed source and export a signed eligible IPA")
    build.add_argument("--build-number")
    for command in ["upload", "external", "app-store"]:
        p = sub.add_parser(command)
        p.add_argument("--manifest", type=Path, required=True)
        p.add_argument("--timeout-seconds", type=timeout_seconds, default=3600)
    args = parser.parse_args()
    credentials = read_credentials()
    api = AppStoreAPI(credentials.issuer, credentials.key_id, credentials.key.read_text())
    if args.command == "build":
        build_local(api, credentials, args.build_number)
    elif args.command == "upload":
        upload(args.manifest, api, credentials, args.timeout_seconds)
    else:
        promote(args.manifest, api, args.command, args.timeout_seconds)


if __name__ == "__main__":
    try:
        main()
    except (KeyError, ValueError, RuntimeError, TimeoutError, OSError) as error:
        print(str(error), file=sys.stderr)
        sys.exit(1)
