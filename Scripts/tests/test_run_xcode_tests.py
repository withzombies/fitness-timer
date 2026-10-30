"""Verify the bounded native test runner preserves real process results."""

import os
from pathlib import Path
import subprocess
import sys
import unittest


class XcodeTestRunnerTests(unittest.TestCase):
    def run_child(self, code, timeout="10"):
        environment = dict(os.environ, XCODE_TEST_TIMEOUT_SECONDS=timeout)
        return subprocess.run(
            [sys.executable, str(Path(__file__).parents[1] / "run_xcode_tests.py"),
             sys.executable, "-c", code],
            env=environment, capture_output=True, text=True, timeout=15,
        )

    def test_success_is_preserved(self):
        self.assertEqual(self.run_child("print('finished')").returncode, 0)

    def test_failure_is_preserved(self):
        self.assertEqual(self.run_child("raise SystemExit(9)").returncode, 9)

    def test_timeout_fails_and_explicitly_reports_unpassed_gate(self):
        result = self.run_child("import time; time.sleep(5)", timeout="1")
        self.assertEqual(result.returncode, 124)
        self.assertIn("UI test gate has NOT passed", result.stderr)


if __name__ == "__main__":
    unittest.main()
