#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
xcodegen generate
swiftformat --lint .
swiftlint lint --strict
swift test -Xswiftc -warnings-as-errors
simulator_id="${SIMULATOR_ID:-$(xcrun simctl list devices available --json | python3 Scripts/select_simulator.py "${SIMULATOR_NAME:-iPhone 17 Pro}")}"
destination="platform=iOS Simulator,id=$simulator_id"
common=(-project FitnessTimer.xcodeproj -scheme FitnessTimer -destination "$destination" -derivedDataPath .build/DerivedData CODE_SIGNING_ALLOWED=NO)
xcodebuild "${common[@]}" -configuration Debug build
xcodebuild "${common[@]}" -configuration Release build
xcodebuild "${common[@]}" -configuration Debug build-for-testing
mkdir -p .build/Results
result_path=".build/Results/${simulator_id}-$(date -u +%Y%m%dT%H%M%SZ).xcresult"
python3 Scripts/run_xcode_tests.py xcodebuild "${common[@]}" -configuration Debug -resultBundlePath "$result_path" -parallel-testing-enabled NO test-without-building
