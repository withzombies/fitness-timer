#!/bin/bash
# Render the FIT TMR icon marks (Design/Icons/*.svg) into the opaque 1024x1024 PNGs
# that each asset catalog's AppIcon set expects. Chrome is used because the marks rely
# on SVG textLength, which librsvg does not honor; ImageMagick strips the alpha channel.
set -euo pipefail
cd "$(dirname "$0")/.."
chrome="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
[ -x "$chrome" ] || { echo "Chrome not found at $chrome; set CHROME." >&2; exit 1; }
work=.build/icons
rm -rf "$work"
mkdir -p "$work/profile"
render() { # svg destination
    local raw="$work/$(basename "$1" .svg).png"
    "$chrome" --headless=new --disable-gpu --hide-scrollbars --no-first-run --disable-extensions \
        --user-data-dir="$PWD/$work/profile" --force-device-scale-factor=1 --window-size=1024,1024 \
        --virtual-time-budget=2000 --screenshot="$PWD/$raw" "file://$PWD/$1" 2>/dev/null
    magick "$raw" -alpha off "PNG24:$2"
    magick identify -format "%f %wx%h %[channels]\n" "$2"
}
render Design/Icons/FitTmrMark-app.svg FitnessTimer/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
render Design/Icons/FitTmrMark-watch.svg FitnessTimerWatch/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
