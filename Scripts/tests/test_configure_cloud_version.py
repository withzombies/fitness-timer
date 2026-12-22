"""Verify Xcode Cloud archive version selection without a live App Store request."""

from io import BytesIO
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
from urllib.error import URLError

from Scripts import configure_cloud_version


ROOT = Path(__file__).resolve().parents[2]
ORIGINAL = "// Shared build policy\nCURRENT_PROJECT_VERSION = 1\nMARKETING_VERSION = 2.0.0\n"


def store_response(version, track_id=6828951924, bundle_id="dev.aquilon.fitnesstimer"):
    return BytesIO(json.dumps({
        "resultCount": 1,
        "results": [{"trackId": track_id, "bundleId": bundle_id, "version": version}],
    }).encode())


class CloudVersionConfigurationTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.config = Path(temporary.name) / "Shared.xcconfig"
        self.config.write_text(ORIGINAL)
        self.environment = {"CI_WORKFLOW": "External TestFlight", "CI_XCODEBUILD_ACTION": "archive"}
        lookup = patch.object(configure_cloud_version, "urlopen")
        self.lookup = lookup.start()
        self.addCleanup(lookup.stop)

    def run_archive(self):
        with patch.dict(os.environ, self.environment, clear=True):
            configure_cloud_version.configure(self.config)

    def test_branch_archives_use_next_major_and_keep_build_number(self):
        for live, expected in [("1.0.0", "2.0.0"), ("2.0.0", "3.0.0"), ("9.6.1", "10.0.0")]:
            with self.subTest(live=live):
                self.lookup.return_value = store_response(live)
                self.run_archive()
                self.assertEqual(self.config.read_text(), ORIGINAL.replace("2.0.0", expected))
        self.assertEqual(self.lookup.call_count, 3)

    def test_release_tag_must_match_next_major_and_sets_shared_version(self):
        self.environment.update(CI_WORKFLOW="App Store Release", CI_GIT_REF="refs/tags/release-3.0.0")
        self.lookup.return_value = store_response("2.0.0")
        self.run_archive()
        self.assertEqual(self.config.read_text(), ORIGINAL.replace("2.0.0", "3.0.0"))

    def test_closed_release_tag_is_rejected_in_external_testflight_too(self):
        self.environment["CI_TAG"] = "release-2.0.0"
        self.lookup.return_value = store_response("2.0.0")
        with self.assertRaisesRegex(ValueError, "release-3.0.0"):
            self.run_archive()
        self.assertEqual(self.config.read_text(), ORIGINAL)

    def test_app_store_workflow_requires_a_release_tag(self):
        self.environment.update(CI_WORKFLOW="App Store Release", CI_GIT_REF="refs/heads/main")
        with self.assertRaisesRegex(ValueError, "release-"):
            self.run_archive()
        self.lookup.assert_not_called()

    def test_non_delivery_archives_and_native_tests_skip_the_lookup(self):
        for workflow, action in [("Default", "archive"), ("External TestFlight", "build-for-testing")]:
            with self.subTest(workflow=workflow, action=action):
                self.environment.update(CI_WORKFLOW=workflow, CI_XCODEBUILD_ACTION=action)
                self.run_archive()
        self.lookup.assert_not_called()
        self.assertEqual(self.config.read_text(), ORIGINAL)

    def test_failed_or_unexpected_lookup_cannot_stamp_a_version(self):
        self.lookup.side_effect = URLError("offline")
        with self.assertRaisesRegex(ValueError, "App Store lookup"):
            self.run_archive()
        self.lookup.side_effect = None
        for response in [
            BytesIO(b"not JSON"),
            BytesIO(b'{"resultCount":0,"results":[]}'),
            store_response("2.0.0", track_id=123),
            store_response("2.0.0", bundle_id="dev.other"),
            store_response("2.0.0-beta"),
        ]:
            self.lookup.return_value = response
            with self.assertRaisesRegex(ValueError, "App Store lookup"):
                self.run_archive()
            self.assertEqual(self.config.read_text(), ORIGINAL)

    def test_post_clone_selects_archive_version_after_checking_sources(self):
        hook = (ROOT / "ci_scripts/ci_post_clone.sh").read_text()
        self.assertLess(hook.index("Scripts/check_sources.sh"),
                        hook.index("python3 -m Scripts.configure_cloud_version"))
