#!/usr/bin/env python3
"""Select short delivery tests in Xcode Cloud's temporary checkout only."""

import json
import os
from pathlib import Path


DELIVERY_WORKFLOWS = {"External TestFlight", "App Store Release"}


def selection_count(plan, name, expected_count):
    targets = plan["testTargets"]
    expected_targets = {name + "Tests", name + "UITests"}
    if len(targets) != 2 or {target["target"]["name"] for target in targets} != expected_targets:
        raise ValueError(f"{name}: expected one unit target and one UI target")
    count = 0
    for target in targets:
        if target.get("skipped", False):
            raise ValueError(f"{name}: smoke targets must be enabled")
        selection = target["selectedTests"]
        if target["target"]["name"] == name + "Tests":
            if not isinstance(selection, dict) or not selection.get("suites"):
                raise ValueError(f"{name}: Swift Testing requires suite/function selections")
            identifiers = []
            for suite in selection["suites"]:
                if not suite.get("name") or not suite.get("testFunctions"):
                    raise ValueError(f"{name}: each suite must select functions")
                identifiers.extend(suite["name"] + "/" + function for function in suite["testFunctions"])
        else:
            if not isinstance(selection, list) or not selection:
                raise ValueError(f"{name}: UI tests require explicit XCTest selections")
            identifiers = selection
        if not all(isinstance(identifier, str) and identifier for identifier in identifiers):
            raise ValueError(f"{name}: test identifiers must be nonempty strings")
        if len(set(identifiers)) != len(identifiers):
            raise ValueError(f"{name}: duplicate smoke tests")
        count += len(identifiers)
    if count != expected_count:
        raise ValueError(f"{name}: expected {expected_count} smoke tests, found {count}")
    return count


def main():
    if os.environ.get("CI_WORKFLOW") not in DELIVERY_WORKFLOWS:
        print("Keeping full test plans for this workflow.")
        return

    plans = Path(__file__).resolve().parents[1] / "TestPlans"
    updates = []
    # Read both platforms before writing so malformed inputs cannot leave half a selection.
    for name, expected_count in [("FitnessTimer", 14), ("FitnessTimerWatch", 6)]:
        destination = plans / (name + ".xctestplan")
        full = json.loads(destination.read_text())
        smoke = json.loads((plans / (name + "CloudSmoke.xctestplan")).read_text())
        count = selection_count(smoke, name, expected_count)
        full["testTargets"] = smoke["testTargets"]
        full["defaultOptions"] = smoke["defaultOptions"]
        updates.append((destination, full, count))

    for destination, plan, count in updates:
        destination.write_text(json.dumps(plan, indent=2) + "\n")
        print(f"{destination.stem}: selected {count} delivery smoke tests; configuration identity preserved.")


if __name__ == "__main__":
    main()
