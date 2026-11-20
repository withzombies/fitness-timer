"""Exercise delivery-plan selection against copies of the committed test plans."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[2]


class CloudTestConfigurationTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        shutil.copytree(ROOT / "TestPlans", self.root / "TestPlans")
        (self.root / "Scripts").mkdir()
        script = ROOT / "Scripts/configure_cloud_tests.py"
        if script.exists():
            shutil.copy(script, self.root / "Scripts")
        self.original = {path.name: path.read_bytes() for path in (self.root / "TestPlans").iterdir()}

    def run_script(self, workflow=None):
        environment = dict(os.environ)
        environment.pop("CI_WORKFLOW", None)
        if workflow is not None:
            environment["CI_WORKFLOW"] = workflow
        return subprocess.run([sys.executable, str(self.root / "Scripts/configure_cloud_tests.py")],
                              env=environment, capture_output=True, text=True, check=False)

    def test_delivery_workflows_select_smoke_tests_and_preserve_configuration_identity(self):
        for workflow in ["External TestFlight", "App Store Release"]:
            with self.subTest(workflow=workflow):
                result = self.run_script(workflow)
                self.assertEqual(result.returncode, 0, result.stderr)
                for name, count in [("FitnessTimer", 14), ("FitnessTimerWatch", 6)]:
                    full_name = name + ".xctestplan"
                    smoke_name = name + "CloudSmoke.xctestplan"
                    original = json.loads(self.original[full_name])
                    smoke = json.loads(self.original[smoke_name])
                    actual = json.loads((self.root / "TestPlans" / full_name).read_text())
                    expected = dict(original, testTargets=smoke["testTargets"],
                                    defaultOptions=smoke["defaultOptions"])
                    self.assertEqual(actual, expected)
                    self.assertEqual(sum(len(selection) if isinstance(selection, list) else
                                         sum(len(suite["testFunctions"]) for suite in selection["suites"])
                                         for selection in (target["selectedTests"] for target in actual["testTargets"])), count)
                    self.assertEqual((self.root / "TestPlans" / smoke_name).read_bytes(), self.original[smoke_name])

    def test_other_workflows_leave_every_plan_byte_for_byte_unchanged(self):
        for workflow in [None, "", "Default", "Default Workflow", "External TestFlight Manual"]:
            with self.subTest(workflow=workflow):
                result = self.run_script(workflow)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual({path.name: path.read_bytes() for path in (self.root / "TestPlans").iterdir()},
                                 self.original)

    def test_invalid_watch_smoke_plan_fails_before_mutating_either_full_plan(self):
        (self.root / "TestPlans/FitnessTimerWatchCloudSmoke.xctestplan").write_text('{}')
        result = self.run_script("External TestFlight")
        self.assertNotEqual(result.returncode, 0)
        for name in ["FitnessTimer", "FitnessTimerWatch"]:
            filename = name + ".xctestplan"
            self.assertEqual((self.root / "TestPlans" / filename).read_bytes(), self.original[filename])

    def test_post_clone_checks_sources_before_selecting_delivery_tests(self):
        hook = (ROOT / "ci_scripts/ci_post_clone.sh").read_text()
        self.assertIn("python3 Scripts/configure_cloud_tests.py", hook)
        self.assertLess(hook.index("Scripts/check_sources.sh"),
                        hook.index("python3 Scripts/configure_cloud_tests.py"))

    def test_swift_testing_selection_uses_native_suite_function_representation(self):
        for name in ["FitnessTimer", "FitnessTimerWatch"]:
            plan = json.loads(self.original[name + "CloudSmoke.xctestplan"])
            selection = plan["testTargets"][0]["selectedTests"]
            self.assertIsInstance(selection, dict)
            self.assertTrue(selection["suites"])
            for suite in selection["suites"]:
                self.assertTrue(suite["name"])
                self.assertTrue(suite["testFunctions"])
                self.assertTrue(all(function.endswith("()") for function in suite["testFunctions"]))

    def test_invalid_selections_fail_before_mutating_either_full_plan(self):
        for name in ["FitnessTimer", "FitnessTimerWatch"]:
            filename = name + "CloudSmoke.xctestplan"
            original = json.loads(self.original[filename])
            legacy = [suite["name"] + "/" + function
                      for suite in original["testTargets"][0]["selectedTests"]["suites"]
                      for function in suite["testFunctions"]]
            for invalid in [[], {"suites": []}, {"suites": [{"name": "TimerEngineTests"}]},
                            {"suites": [{"name": "TimerEngineTests", "testFunctions": ["amrapFinishesAtZero()"]}]},
                            legacy]:
                with self.subTest(platform=name, selection=invalid):
                    plan = json.loads(self.original[filename])
                    plan["testTargets"][0]["selectedTests"] = invalid
                    path = self.root / "TestPlans" / filename
                    path.write_text(json.dumps(plan))
                    result = self.run_script("External TestFlight")
                    self.assertNotEqual(result.returncode, 0, result.stdout)
                    for platform in ["FitnessTimer", "FitnessTimerWatch"]:
                        full_name = platform + ".xctestplan"
                        self.assertEqual((self.root / "TestPlans" / full_name).read_bytes(),
                                         self.original[full_name])
                    path.write_bytes(self.original[filename])

    def test_empty_plan_is_rejected_before_mutating_either_full_plan(self):
        path = self.root / "TestPlans/FitnessTimerWatchCloudSmoke.xctestplan"
        plan = json.loads(path.read_text())
        plan["testTargets"] = []
        path.write_text(json.dumps(plan))
        result = self.run_script("External TestFlight")
        self.assertNotEqual(result.returncode, 0)
        for name in ["FitnessTimer", "FitnessTimerWatch"]:
            filename = name + ".xctestplan"
            self.assertEqual((self.root / "TestPlans" / filename).read_bytes(), self.original[filename])
