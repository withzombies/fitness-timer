"""Exercise simulator selection with inventories from multiple platforms/runtimes."""

import json
from pathlib import Path
import subprocess
import sys
import unittest


class SimulatorSelectionTests(unittest.TestCase):
    def select(self, name, platform=None):
        inventory = {
            "devices": {
                "com.apple.CoreSimulator.SimRuntime.iOS-26-5": [
                    {"name": "Phone", "udid": "phone-old", "isAvailable": True}
                ],
                "com.apple.CoreSimulator.SimRuntime.iOS-27-2": [
                    {"name": "Phone", "udid": "phone-new", "isAvailable": True},
                    {"name": "Watch", "udid": "wrong-platform", "isAvailable": True},
                ],
                "com.apple.CoreSimulator.SimRuntime.watchOS-27-2": [
                    {"name": "Watch", "udid": "watch-new", "isAvailable": True},
                    {"name": "Unavailable", "udid": "missing", "isAvailable": False},
                ],
            }
        }
        command = [sys.executable, str(Path(__file__).parents[1] / "select_simulator.py"), name]
        if platform:
            command.append(platform)
        return subprocess.run(command, input=json.dumps(inventory), capture_output=True, text=True)

    def test_watch_selection_uses_watch_runtime(self):
        result = self.select("Watch", "watchOS")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.strip(), "watch-new")

    def test_default_uses_newest_ios_runtime(self):
        result = self.select("Phone")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.strip(), "phone-new")

    def test_unavailable_device_fails_with_a_useful_message(self):
        result = self.select("Unavailable", "watchOS")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("No available watchOS simulator named 'Unavailable'", result.stderr)
        self.assertIn("Set WATCH_SIMULATOR_NAME or WATCH_SIMULATOR_ID.", result.stderr)

    def test_missing_phone_names_the_phone_settings(self):
        result = self.select("Missing")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("No available iOS simulator named 'Missing'", result.stderr)
        self.assertIn("Set SIMULATOR_NAME or SIMULATOR_ID.", result.stderr)


if __name__ == "__main__":
    unittest.main()
