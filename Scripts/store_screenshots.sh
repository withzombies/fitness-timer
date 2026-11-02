#!/bin/bash
# Capture real screens on the App Store reference simulators in every App Store language and compose the
# marketing screenshots into Marketing/AppStore. Needs Xcode, Google Chrome (headless) and ImageMagick.
# Set STORE_OUTPUT_DIR to validate compositions outside Marketing/AppStore, STORE_LANGUAGES
# (for example "de ja") to capture only some languages, STORE_DEVICES (any of "iphone ipad duo watch")
# to capture only some devices, and STORE_SLOTS (for example "iphone-duo") to compose only those App Store slots.
# Override STORE_IPHONE_NAME/ID, STORE_IPAD_NAME/ID, STORE_DUO_NAME/ID, STORE_WATCH_NAME/ID and CHROME as needed.
# The iPhone Duo run opens the device through Device Hub's Open control (Scripts/duo_pose.applescript), so the
# terminal needs Accessibility access; set STORE_DUO_NAME to the simulator's name when you set STORE_DUO_ID.
set -euo pipefail
cd "$(dirname "$0")/.."
inventory="$(xcrun simctl list devices available --json)"
devices="${STORE_DEVICES:-iphone ipad duo watch}"
wants() { # device
    [[ " $devices " == *" $1 "* ]]
}
simulator() { # name [platform]
    printf '%s' "$inventory" | python3 Scripts/select_simulator.py "$@"
}
duo_name="${STORE_DUO_NAME:-iPhone Duo}"
if wants iphone; then phone="${STORE_IPHONE_ID:-$(simulator "${STORE_IPHONE_NAME:-iPhone 17 Pro Max}")}"; fi
if wants ipad; then ipad="${STORE_IPAD_ID:-$(simulator "${STORE_IPAD_NAME:-iPad Pro 13-inch (M5)}")}"; fi
if wants duo; then duo="${STORE_DUO_ID:-$(simulator "$duo_name")}"; fi
if wants watch; then watch="${STORE_WATCH_ID:-$(simulator "${STORE_WATCH_NAME:-Apple Watch Series 12 (46mm)}" watchOS)}"; fi
languages="${STORE_LANGUAGES:-$(python3 Scripts/store_assets.py languages)}"
work=.build/store
rm -rf "$work"
mkdir -p "$work/results" "$work/raw"
destination() { # platform udid
    printf '%s' "platform=$1 Simulator,id=$2"
}
build() { # scheme platform udid
    xcodebuild -project FitnessTimer.xcodeproj -scheme "$1" -testPlan "$1Store" -destination "$(destination "$2" "$3")" \
        -derivedDataPath .build/DerivedData -configuration Debug CODE_SIGNING_ALLOWED=NO build-for-testing
}
open_duo() { # udid
    # Show the device in Device Hub, unfold it, and wait for the inner display to take over.
    xcrun simctl bootstatus "$1" -b
    open -a "$(xcode-select -p)/../Applications/DeviceHub.app" --args -CurrentDeviceUDID "$1"
    sleep 3
    osascript Scripts/duo_pose.applescript "$duo_name" Open
    sleep 5
}
capture() { # label scheme platform udid
    local common=(-project FitnessTimer.xcodeproj -scheme "$2" -testPlan "$2Store" -destination "$(destination "$3" "$4")"
        -derivedDataPath .build/DerivedData -configuration Debug CODE_SIGNING_ALLOWED=NO)
    xcrun simctl bootstatus "$4" -b
    if [ "$3" = iOS ]; then
        xcrun simctl status_bar "$4" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
    fi
    for language in $languages; do
        # xcodebuild gives TEST_RUNNER_ variables to the test runner without the prefix (STORE_LANGUAGE).
        # STORE_DEVICE gives the iPhone Duo captures their "duo-" names and skips the phone-only tests there.
        TEST_RUNNER_STORE_LANGUAGE="$language" TEST_RUNNER_STORE_DEVICE="${STORE_DEVICE:-}" \
            python3 Scripts/run_xcode_tests.py xcodebuild "${common[@]}" \
            -resultBundlePath "$work/results/$language-$1.xcresult" -parallel-testing-enabled NO test-without-building
        mkdir -p "$work/raw/$language"
        xcrun xcresulttool export attachments --path "$work/results/$language-$1.xcresult" \
            --output-path "$work/raw/$language/$1" --filter 'store-*'
    done
    if [ "$3" = iOS ]; then
        xcrun simctl status_bar "$4" clear
    fi
}
# Build each scheme with its Store test plan once, then capture the devices at the same time on their own simulators.
if wants iphone || wants ipad || wants duo; then build FitnessTimer iOS "${phone:-${ipad:-$duo}}"; fi
if wants watch; then build FitnessTimerWatch watchOS "$watch"; fi
if wants duo; then open_duo "$duo"; fi
jobs_started=()
logs=()
start() { # label scheme platform udid [store device]
    STORE_DEVICE="${5:-}" capture "$1" "$2" "$3" "$4" > "$work/$1.log" 2>&1 &
    jobs_started+=("$!")
    logs+=("$work/$1.log")
}
if wants iphone; then start iphone FitnessTimer iOS "$phone"; fi
if wants ipad; then start ipad FitnessTimer iOS "$ipad"; fi
if wants duo; then start duo FitnessTimer iOS "$duo" duo; fi
if wants watch; then start watch FitnessTimerWatch watchOS "$watch"; fi
failed=0
for job in "${jobs_started[@]}"; do
    wait "$job" || failed=1
done
if [ "$failed" -ne 0 ]; then
    tail -n 40 "${logs[@]}" >&2
    exit 1
fi
slots=()
for slot in ${STORE_SLOTS:-}; do
    slots+=(--slot "$slot")
done
for language in $languages; do
    python3 Scripts/store_assets.py compose --language "$language" --raw "$work/raw/$language" \
        --out "${STORE_OUTPUT_DIR:-Marketing/AppStore}" ${slots[@]+"${slots[@]}"} \
        --chrome "${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
done
