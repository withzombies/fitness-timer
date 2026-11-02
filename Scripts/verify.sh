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
result_root="$(mktemp -d ".build/Results/Verification-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX")"

# Each job has its own build database and simulator. Test classes run in parallel on clones of that simulator;
# xcodebuild picks the iOS worker count; the watch uses one worker, because watch UI taps miss under heavy load
# and the watch still finishes before iOS. UI_TEST_WORKERS / WATCH_UI_TEST_WORKERS override either count.
# build-for-testing builds Debug, so only Release needs a separate build. Each job first boots its simulator.
verify_platform() (
    scheme="$1"
    if [ "$scheme" = FitnessTimer ]; then
        device="$simulator_id"
        destination="platform=iOS Simulator,id=$device"
        workers="${UI_TEST_WORKERS:-}"
    else
        device="$watch_simulator_id"
        destination="platform=watchOS Simulator,id=$device"
        workers="${WATCH_UI_TEST_WORKERS:-1}"
    fi
    # A shut-down simulator can fail to launch the unit-test host ("No such process"). Boot it and wait.
    xcrun simctl bootstatus "$device" -b
    common=(-project FitnessTimer.xcodeproj -scheme "$scheme" -destination "$destination"
        -derivedDataPath ".build/DerivedData/$scheme" CODE_SIGNING_ALLOWED=NO)
    parallel=(-parallel-testing-enabled YES)
    if [ -n "$workers" ]; then
        parallel+=(-parallel-testing-worker-count "$workers")
    fi
    xcodebuild "${common[@]}" -configuration Release build
    xcodebuild "${common[@]}" -testPlan "$scheme" -configuration Debug build-for-testing
    python3 Scripts/run_xcode_tests.py xcodebuild "${common[@]}" -testPlan "$scheme" -configuration Debug \
        -resultBundlePath "$result_root/$scheme.xcresult" "${parallel[@]}" test-without-building
)

schemes=(FitnessTimer FitnessTimerWatch)
pids=()
for scheme in "${schemes[@]}"; do
    echo "Starting $scheme; log: $result_root/$scheme.log"
    verify_platform "$scheme" > "$result_root/$scheme.log" 2>&1 &
    pids+=($!)
done

# A bare wait loses child failures. Wait for both explicit PIDs even if the first job fails.
status=0
for index in "${!schemes[@]}"; do
    scheme="${schemes[$index]}"
    if wait "${pids[$index]}"; then
        echo "$scheme passed; results: $result_root/$scheme.xcresult"
    else
        result=$?
        echo "$scheme failed (exit $result); inspect $result_root/$scheme.log" >&2
        status=1
    fi
done
exit "$status"
