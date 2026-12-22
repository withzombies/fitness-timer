"""Stamp the next App Store major version into Xcode Cloud delivery archives."""

import json
import os
from pathlib import Path
import re
from urllib.request import urlopen

from Scripts.configure_cloud_tests import DELIVERY_WORKFLOWS


APP_ID = 6828951924
BUNDLE_ID = "dev.aquilon.fitnesstimer"
LOOKUP_URL = f"https://itunes.apple.com/lookup?id={APP_ID}&country=us"
VERSION_SETTING = re.compile(r"^(MARKETING_VERSION[ \t]*=[ \t]*)[^\r\n]+$", re.MULTILINE)


def next_major_version():
    try:
        with urlopen(LOOKUP_URL, timeout=15) as response:
            payload = json.load(response)
    except (OSError, ValueError) as error:
        raise ValueError(f"App Store lookup failed: {error}") from error

    results = payload.get("results") if isinstance(payload, dict) else None
    if not isinstance(results, list) or len(results) != 1 or not isinstance(results[0], dict):
        raise ValueError(f"App Store lookup did not return one result for app {APP_ID}.")
    result = results[0]
    if result.get("trackId") != APP_ID or result.get("bundleId") != BUNDLE_ID:
        raise ValueError(f"App Store lookup returned a different app than {APP_ID} ({BUNDLE_ID}).")
    live = result.get("version")
    if not isinstance(live, str) or not re.fullmatch(r"[0-9]+(?:\.[0-9]+){0,2}", live):
        raise ValueError("App Store lookup returned an invalid marketing version.")
    version = f"{int(live.split('.')[0]) + 1}.0.0"
    print(f"App Store US version: {live}. Next major version: {version}.")
    return version


def configure(config):
    workflow = os.environ.get("CI_WORKFLOW")
    if workflow not in DELIVERY_WORKFLOWS or os.environ.get("CI_XCODEBUILD_ACTION") != "archive":
        return

    tag = os.environ.get("CI_TAG") or os.environ.get("CI_GIT_REF", "").removeprefix("refs/tags/")
    if workflow == "App Store Release" and not tag.startswith("release-"):
        raise ValueError("App Store Release requires a release-<major>.0.0 tag.")
    version = next_major_version()
    if tag.startswith("release-") and tag != f"release-{version}":
        raise ValueError(f"Tag {tag} does not match the next App Store version. Expected release-{version}.")

    updated, count = VERSION_SETTING.subn(lambda setting: setting[1] + version, config.read_text())
    if count != 1:
        raise ValueError(f"Expected one MARKETING_VERSION assignment in {config}.")
    config.write_text(updated)
    print(f"Xcode Cloud archive marketing version: {version}.")


if __name__ == "__main__":
    try:
        configure(Path(__file__).resolve().parents[1] / "Configuration/Shared.xcconfig")
    except (OSError, ValueError) as error:
        raise SystemExit(str(error)) from error
