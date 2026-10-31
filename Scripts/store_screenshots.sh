#!/bin/bash
# Capture real screens on the App Store reference simulators in every App Store language and compose the
# marketing screenshots into Marketing/AppStore. Needs Xcode, Google Chrome (headless) and ImageMagick.
# Set STORE_OUTPUT_DIR to validate compositions outside Marketing/AppStore, and STORE_LANGUAGES
# (for example "de ja") to capture only some languages.
# Override STORE_IPHONE_NAME/ID, STORE_IPAD_NAME/ID, STORE_WATCH_NAME/ID and CHROME as needed.
set -euo pipefail
cd "$(dirname "$0")/.."
inventory="$(xcrun simctl list devices available --json)"
phone="${STORE_IPHONE_ID:-$(printf '%s' "$inventory" | python3 Scripts/select_simulator.py "${STORE_IPHONE_NAME:-iPhone 17 Pro Max}")}"
ipad="${STORE_IPAD_ID:-$(printf '%s' "$inventory" | python3 Scripts/select_simulator.py "${STORE_IPAD_NAME:-iPad Pro 13-inch (M5)}")}"
watch="${STORE_WATCH_ID:-$(printf '%s' "$inventory" | python3 Scripts/select_simulator.py "${STORE_WATCH_NAME:-Apple Watch Series 12 (46mm)}" watchOS)}"
languages="${STORE_LANGUAGES:-$(python3 Scripts/store_assets.py languages)}"
work=.build/store
rm -rf "$work"
mkdir -p "$work/results" "$work/raw"
destination() { # platform udid
    printf '%s' "platform=$1 Simulator,id=$2"
}
build() { # scheme platform udid
    xcodebuild -project FitnessTimer.xcodeproj -scheme "$1" -testPlan "$1" -destination "$(destination "$2" "$3")" \
        -derivedDataPath .build/DerivedData -configuration Debug CODE_SIGNING_ALLOWED=NO build-for-testing
}
capture() { # label scheme platform udid
    local common=(-project FitnessTimer.xcodeproj -scheme "$2" -testPlan "$2" -destination "$(destination "$3" "$4")"
        -derivedDataPath .build/DerivedData -configuration Debug CODE_SIGNING_ALLOWED=NO)
    xcrun simctl bootstatus "$4" -b
    if [ "$3" = iOS ]; then
        xcrun simctl status_bar "$4" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
    fi
    for language in $languages; do
        # xcodebuild gives TEST_RUNNER_ variables to the test runner without the prefix (STORE_LANGUAGE).
        TEST_RUNNER_STORE_LANGUAGE="$language" python3 Scripts/run_xcode_tests.py xcodebuild "${common[@]}" \
            -resultBundlePath "$work/results/$language-$1.xcresult" -parallel-testing-enabled NO test-without-building
        mkdir -p "$work/raw/$language"
        xcrun xcresulttool export attachments --path "$work/results/$language-$1.xcresult" \
            --output-path "$work/raw/$language/$1" --filter 'store-*'
    done
    if [ "$3" = iOS ]; then
        xcrun simctl status_bar "$4" clear
    fi
}
# Build each scheme once, then capture the three devices at the same time; each has its own simulator.
build FitnessTimerStore iOS "$phone"
build FitnessTimerWatchStore watchOS "$watch"
capture iphone FitnessTimerStore iOS "$phone" > "$work/iphone.log" 2>&1 &
iphone_job=$!
capture ipad FitnessTimerStore iOS "$ipad" > "$work/ipad.log" 2>&1 &
ipad_job=$!
capture watch FitnessTimerWatchStore watchOS "$watch" > "$work/watch.log" 2>&1 &
watch_job=$!
failed=0
for job in "$iphone_job" "$ipad_job" "$watch_job"; do
    wait "$job" || failed=1
done
if [ "$failed" -ne 0 ]; then
    tail -n 40 "$work"/iphone.log "$work"/ipad.log "$work"/watch.log >&2
    exit 1
fi
for language in $languages; do
    python3 Scripts/store_assets.py compose --language "$language" --raw "$work/raw/$language" \
        --out "${STORE_OUTPUT_DIR:-Marketing/AppStore}" \
        --chrome "${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
done
