#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
swiftformat --lint . --config .swiftformat --unexclude .
swiftlint lint --strict
python3 -m unittest discover -s Scripts/tests
swift test -Xswiftc -warnings-as-errors
simulator_id="${SIMULATOR_ID:-$(xcrun simctl list devices available --json | python3 Scripts/select_simulator.py "${SIMULATOR_NAME:-iPhone 17 Pro}")}"
watch_simulator_id="${WATCH_SIMULATOR_ID:-$(xcrun simctl list devices available --json | python3 Scripts/select_simulator.py "${WATCH_SIMULATOR_NAME:-Apple Watch Series 12 (42mm)}" watchOS)}"
mkdir -p .build/Results
for scheme in FitnessTimer FitnessTimerWatch; do
    if [ "$scheme" = FitnessTimer ]; then
        destination="platform=iOS Simulator,id=$simulator_id"
    else
        destination="platform=watchOS Simulator,id=$watch_simulator_id"
    fi
    common=(-project FitnessTimer.xcodeproj -scheme "$scheme" -destination "$destination" -derivedDataPath .build/DerivedData CODE_SIGNING_ALLOWED=NO)
    xcodebuild "${common[@]}" -configuration Debug build
    xcodebuild "${common[@]}" -configuration Release build
    xcodebuild "${common[@]}" -testPlan "$scheme" -configuration Debug build-for-testing
    result_path=".build/Results/${scheme}-$(date -u +%Y%m%dT%H%M%SZ).xcresult"
    python3 Scripts/run_xcode_tests.py xcodebuild "${common[@]}" -testPlan "$scheme" -configuration Debug -resultBundlePath "$result_path" -parallel-testing-enabled NO test-without-building
done
