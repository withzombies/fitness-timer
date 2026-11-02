"""Exercise the real verification shell with external tools replaced at the process boundary."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest import mock


TOOL = r'''import json, os
from pathlib import Path
import sys, time
name = Path(sys.argv[0]).name
args = sys.argv[1:]
root = Path(os.environ["FAKE_STATE"])
def record(event):
    descriptor = os.open(root / "events.jsonl", os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o600)
    os.write(descriptor, (json.dumps(event) + "\n").encode())
    os.close(descriptor)
record({"tool": name, "args": args})
if name == "python3" and args[0] in ("Scripts/run_xcode_tests.py", "Scripts/select_simulator.py"):
    os.execv(os.environ["REAL_PYTHON"], [os.environ["REAL_PYTHON"], *args])
if name == "xcrun" and args[:2] == ["simctl", "list"]:
    print(json.dumps({"devices": {
        "com.apple.CoreSimulator.SimRuntime.iOS-27-2": [
            {"name": "Phone", "udid": "phone-by-name", "isAvailable": True},
            {"name": "Watch", "udid": "wrong-platform", "isAvailable": True}],
        "com.apple.CoreSimulator.SimRuntime.watchOS-27-2": [
            {"name": "Watch", "udid": "watch-by-name", "isAvailable": True}]}}))
    raise SystemExit(0)
if name != "xcodebuild":
    raise SystemExit(3 if name == os.environ.get("FAIL_TOOL") else 0)
scheme = args[args.index("-scheme") + 1]
other = "FitnessTimerWatch" if scheme == "FitnessTimer" else "FitnessTimer"
if args[-1] == "build":
    (root / scheme).touch()
    deadline = time.monotonic() + 3
    while os.environ.get("REQUIRE_OVERLAP") and not (root / other).exists():
        if time.monotonic() >= deadline:
            print("The other platform never started concurrently", flush=True)
            raise SystemExit(90)
        time.sleep(0.01)
print(scheme + " " + args[-1], flush=True)
if scheme == os.environ.get("FAIL_BUILD_SCHEME") and args[-1] == "build":
    raise SystemExit(67)
if args[-1] == "test-without-building":
    result = Path(args[args.index("-resultBundlePath") + 1])
    result.mkdir()
    if scheme in os.environ.get("FAIL_SCHEMES", "").split(","):
        print(scheme + " failed test gate", flush=True)
        raise SystemExit(65 if scheme == "FitnessTimer" else 66)
'''


# Settings that verify.sh or the fake tools read. Each test sets the ones it needs; none come from the caller.
CONTROLLED = {"SIMULATOR_ID", "SIMULATOR_NAME", "WATCH_SIMULATOR_ID", "WATCH_SIMULATOR_NAME", "UI_TEST_WORKERS",
              "WATCH_UI_TEST_WORKERS", "FAIL_TOOL", "FAIL_BUILD_SCHEME", "FAIL_SCHEMES", "REQUIRE_OVERLAP"}


class VerificationOrchestrationTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        scripts = self.root / "Scripts"
        scripts.mkdir()
        original = Path(__file__).parents[1]
        for name in ["verify.sh", "check_sources.sh", "run_xcode_tests.py", "select_simulator.py"]:
            shutil.copy(original / name, scripts / name)
        commands = self.root / "commands"
        commands.mkdir()
        for name in ["swiftformat", "swiftlint", "swift", "python3", "xcodebuild", "xcrun"]:
            path = commands / name
            path.write_text("#!" + sys.executable + "\n" + TOOL)
            path.chmod(0o755)
        inherited = {key: value for key, value in os.environ.items() if key not in CONTROLLED}
        self.environment = dict(inherited, PATH=str(commands) + os.pathsep + os.environ["PATH"],
                                FAKE_STATE=str(self.root), REAL_PYTHON=sys.executable,
                                SIMULATOR_ID="phone-destination", WATCH_SIMULATOR_ID="watch-destination")

    def run_verify(self, **environment):
        result = subprocess.run(["bash", "Scripts/verify.sh"], cwd=self.root,
                                env=dict(self.environment, **environment), capture_output=True,
                                text=True, timeout=15)
        events = [json.loads(line) for line in (self.root / "events.jsonl").read_text().splitlines()]
        return result, events

    def test_platforms_overlap_with_isolated_builds_and_all_existing_gates(self):
        result, events = self.run_verify(REQUIRE_OVERLAP="1")
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual([event["tool"] for event in events[:4]],
                         ["swiftformat", "swiftlint", "python3", "swift"])
        self.assertEqual(events[0]["args"], ["--lint", ".", "--config", ".swiftformat", "--unexclude", "."])
        self.assertEqual(events[1]["args"], ["lint", "--strict"])
        self.assertEqual(events[2]["args"], ["-m", "unittest", "discover", "-s", "Scripts/tests"])
        self.assertEqual(events[3]["args"], ["test", "-Xswiftc", "-warnings-as-errors"])
        jobs = {}
        for scheme, destination in [("FitnessTimer", "iOS Simulator,id=phone-destination"),
                                    ("FitnessTimerWatch", "watchOS Simulator,id=watch-destination")]:
            calls = [event["args"] for event in events if event["tool"] == "xcodebuild"
                     and event["args"][event["args"].index("-scheme") + 1] == scheme]
            self.assertEqual([call[-1] for call in calls],
                             ["build", "build-for-testing", "test-without-building"])
            self.assertEqual([call[call.index("-configuration") + 1] for call in calls],
                             ["Release", "Debug", "Debug"])
            for call in calls:
                self.assertEqual(call[call.index("-destination") + 1], "platform=" + destination)
                self.assertIn("CODE_SIGNING_ALLOWED=NO", call)
            for call in calls[1:]:
                self.assertEqual(call[call.index("-testPlan") + 1], scheme)
            # Parallel workers run test classes on simulator clones. xcodebuild picks the iOS count; watch UI taps
            # miss under heavy load, so the watch defaults to one worker (it still finishes before iOS).
            self.assertEqual(calls[-1][calls[-1].index("-parallel-testing-enabled") + 1], "YES")
            if scheme == "FitnessTimer":
                self.assertNotIn("-parallel-testing-worker-count", calls[-1])
            else:
                self.assertEqual(calls[-1][calls[-1].index("-parallel-testing-worker-count") + 1], "1")
            self.assertEqual(len([event for event in events if event["tool"] == "python3"
                                 and event["args"][0] == "Scripts/run_xcode_tests.py"
                                 and scheme in event["args"]]), 1)
            self.assertEqual(len({call[call.index("-derivedDataPath") + 1] for call in calls}), 1)
            jobs[scheme] = calls
        self.assertNotEqual(jobs["FitnessTimer"][0][jobs["FitnessTimer"][0].index("-derivedDataPath") + 1],
                            jobs["FitnessTimerWatch"][0][jobs["FitnessTimerWatch"][0].index("-derivedDataPath") + 1])
        self.assertEqual(len(list((self.root / ".build/Results").rglob("*.xcresult"))), 2)
        logs = list((self.root / ".build/Results").rglob("*.log"))
        self.assertEqual(len(logs), 2)
        for scheme in jobs:
            self.assertTrue(any(scheme + " test-without-building" in path.read_text() for path in logs))

    def test_settings_of_the_calling_shell_do_not_change_the_run(self):
        # distribute.py runs these tests inside a real verification, so a caller's UI_TEST_WORKERS (or a fake-tool
        # switch) must not reach the shell under test.
        inherited = {"UI_TEST_WORKERS": "4", "WATCH_UI_TEST_WORKERS": "3", "SIMULATOR_NAME": "Other phone",
                     "WATCH_SIMULATOR_NAME": "Other watch", "FAIL_SCHEMES": "FitnessTimer", "FAIL_TOOL": "swiftlint"}
        with mock.patch.dict(os.environ, inherited):
            self.setUp()
        result, events = self.run_verify()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        tests = {event["args"][event["args"].index("-scheme") + 1]: event["args"] for event in events
                 if event["tool"] == "xcodebuild" and event["args"][-1] == "test-without-building"}
        self.assertNotIn("-parallel-testing-worker-count", tests["FitnessTimer"])
        watch = tests["FitnessTimerWatch"]
        self.assertEqual(watch[watch.index("-parallel-testing-worker-count") + 1], "1")

    def test_worker_counts_can_be_set_per_platform(self):
        result, events = self.run_verify(UI_TEST_WORKERS="3", WATCH_UI_TEST_WORKERS="2")
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        for scheme, workers in [("FitnessTimer", "3"), ("FitnessTimerWatch", "2")]:
            test = [event["args"] for event in events if event["tool"] == "xcodebuild"
                    and event["args"][-1] == "test-without-building"
                    and event["args"][event["args"].index("-scheme") + 1] == scheme][0]
            self.assertEqual(test[test.index("-parallel-testing-worker-count") + 1], workers)

    def test_both_platform_failures_are_reported_after_both_jobs_finish(self):
        result, events = self.run_verify(FAIL_SCHEMES="FitnessTimer,FitnessTimerWatch")
        self.assertNotEqual(result.returncode, 0)
        for scheme, status in [("FitnessTimer", 65), ("FitnessTimerWatch", 66)]:
            self.assertIn(f"{scheme} failed (exit {status})", result.stdout + result.stderr)
            self.assertTrue(any(event["tool"] == "xcodebuild" and scheme in event["args"]
                                and event["args"][-1] == "test-without-building" for event in events))
        self.assertEqual(len(list((self.root / ".build/Results").rglob("*.xcresult"))), 2)

    def test_ios_failure_does_not_prevent_watch_completion(self):
        result, events = self.run_verify(FAIL_SCHEMES="FitnessTimer")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("FitnessTimer failed (exit 65)", result.stdout + result.stderr)
        self.assertIn("FitnessTimerWatch passed", result.stdout)
        self.assertTrue(any(event["tool"] == "xcodebuild" and "FitnessTimerWatch" in event["args"]
                            and event["args"][-1] == "test-without-building" for event in events))

    def test_watch_failure_is_not_hidden_by_successful_ios_job(self):
        result, _ = self.run_verify(FAIL_SCHEMES="FitnessTimerWatch")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("FitnessTimerWatch failed (exit 66)", result.stdout + result.stderr)
        self.assertIn("FitnessTimer passed", result.stdout)

    def test_failed_build_stops_that_job_but_waits_for_the_other_platform(self):
        result, events = self.run_verify(FAIL_BUILD_SCHEME="FitnessTimer")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("FitnessTimer failed (exit 67)", result.stdout + result.stderr)
        self.assertIn("FitnessTimerWatch passed", result.stdout)
        ios = [event for event in events if event["tool"] == "xcodebuild" and "FitnessTimer" in event["args"]]
        self.assertEqual(len(ios), 1)
        self.assertEqual(ios[0]["args"][-1], "build")

    def test_each_simulator_is_booted_before_its_tests_run(self):
        # A shut-down simulator can fail to launch the unit-test host ("No such process"), so each job boots its
        # simulator and waits for it before the tests start.
        result, events = self.run_verify()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        for scheme, device in [("FitnessTimer", "phone-destination"), ("FitnessTimerWatch", "watch-destination")]:
            boot = events.index({"tool": "xcrun", "args": ["simctl", "bootstatus", device, "-b"]})
            test = next(index for index, event in enumerate(events) if event["tool"] == "xcodebuild"
                        and event["args"][-1] == "test-without-building" and scheme in event["args"])
            self.assertLess(boot, test, scheme)

    def test_empty_simulator_ids_select_each_simulator_by_name(self):
        result, events = self.run_verify(SIMULATOR_ID="", WATCH_SIMULATOR_ID="", SIMULATOR_NAME="Phone",
                                         WATCH_SIMULATOR_NAME="Watch")
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        selections = [event["args"] for event in events if event["tool"] == "python3"
                      and event["args"][0] == "Scripts/select_simulator.py"]
        self.assertEqual(selections, [["Scripts/select_simulator.py", "Phone"],
                                      ["Scripts/select_simulator.py", "Watch", "watchOS"]])
        for scheme, destination in [("FitnessTimer", "iOS Simulator,id=phone-by-name"),
                                    ("FitnessTimerWatch", "watchOS Simulator,id=watch-by-name")]:
            calls = [event["args"] for event in events if event["tool"] == "xcodebuild"
                     and event["args"][event["args"].index("-scheme") + 1] == scheme]
            self.assertEqual(len(calls), 3, scheme)
            for call in calls:
                self.assertEqual(call[call.index("-destination") + 1], "platform=" + destination)

    def test_missing_simulators_name_the_verify_settings(self):
        for platform, variable, name in [("iOS", "SIMULATOR", "Missing phone"),
                                         ("watchOS", "WATCH_SIMULATOR", "Missing watch")]:
            with self.subTest(platform=platform):
                result, events = self.run_verify(**{f"{variable}_ID": "", f"{variable}_NAME": name})
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(f"No available {platform} simulator named {name!r}.", result.stderr)
                self.assertIn(f"Set {variable}_NAME or {variable}_ID.", result.stderr)
                self.assertFalse([event for event in events if event["tool"] == "xcodebuild"])

    def test_failed_boot_stops_the_tests(self):
        result, events = self.run_verify(FAIL_TOOL="xcrun")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("FitnessTimer failed (exit 3)", result.stdout + result.stderr)
        self.assertIn("FitnessTimerWatch failed (exit 3)", result.stdout + result.stderr)
        self.assertFalse(any(event["tool"] == "xcodebuild" for event in events))

    def test_source_gate_failure_prevents_native_jobs(self):
        result, events = self.run_verify(FAIL_TOOL="swiftlint")
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual([event["tool"] for event in events], ["swiftformat", "swiftlint"])


if __name__ == "__main__":
    unittest.main()
