# Context

## Studied implementations and sources

- Apple, App Store Connect screenshot specifications (fetched 2026-10-30): iPhone large Dynamic Island slot
  accepts 1320×2868; iPad 13" accepts 2752×2064; Apple Watch Series 12/11/10 = 416×496, Ultra 4 = 422×514;
  PNG or JPG without alpha; up to 10 per slot.
  https://developer.apple.com/help/app-store-connect/reference/screenshot-specifications/
- Apple, configuring an app icon with an asset catalog: single 1024×1024 image per platform since Xcode 14,
  `ASSETCATALOG_COMPILER_APPICON_NAME` selects the set; opaque square, system applies the mask.
  https://developer.apple.com/documentation/xcode/configuring-your-app-icon
- `xcrun xcresulttool export attachments --filter` (local Xcode 27.2 help) and ChargePoint's xcparse, which wraps
  the same export for screenshot pipelines. https://github.com/ChargePoint/xcparse
- fastlane frameit's Framefile model (per-screenshot title/keyword text over a background with a device frame)
  as the comparable caption-composition design; this repo ports the design canvas template instead of frameit.
  https://docs.fastlane.tools/actions/frameit/
- XCUITest screenshot capture via `XCTAttachment(screenshot:)` with `.keepAlways`, already used by
  `LaunchTests` and `WatchWorkoutTests`. https://www.simplified.guide/xcuitest/screenshot-capture

## Repository facts verified before coding

- No `.xcassets` existed; the project already configured `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` for both apps.
- Bundled fonts lack Barlow Condensed ExtraBold (800) and Barlow Medium (500) that the canvas uses; both were
  added under `Design/Fonts/` with their OFL notices as design-time dependencies only.
- librsvg does not honor SVG `textLength`, so Chrome renders the icon marks.
- `Fitness Timer.html` / `Fitness Timer-png.zip` at the repo root are the earlier screen design references;
  they contain no icon artwork.
- System Python is 3.9.6; `Scripts/store_assets.py` is stdlib-only.

## Evidence

- Icons: `Scripts/render_icons.sh` (now `python3 Scripts/store_assets.py icons`) produced two 1024×1024 sRGB PNGs with 3 channels (no alpha); both match the
  canvas mark on visual inspection. iPhone 17 Pro Max home screen (simctl screenshot, 2026-10-30) shows the
  FIT TMR icon beside the system apps. The watch icon is compiled into `FitnessTimerWatch.app/Assets.car`;
  the watch simulator's app grid was not screenshot because simctl has no crown press.
- Debug builds of both apps succeed with zero warnings; the built iOS Info.plist carries
  `UILaunchScreen.UIColorName = LaunchBackground` and a populated `CFBundleIcons`.
- `Scripts/store_screenshots.sh` (full run 2026-10-30 15:19–15:21 local): StoreScreenshotTests passed on iPhone
  17 Pro Max (5 captures, iPad test skipped) and iPad Pro 13-inch (M5) (1 capture, phone tests skipped);
  WatchStoreScreenshotTests passed on Apple Watch Series 12 (46mm) (4 captures). A follow-up watch-only
  recapture added an animation settle for the AMRAP counter. `store_assets.py check`: 11 screenshots match
  their slots, all RGB without alpha.
- Visual review of the composed images against the canvas boards: headline, subtitle, theme, device frame and
  footer layout match; digits read 0:42 / Round 4 of 10, 7:24 with 7 rounds, 0:18 Round 3 of 5, 1:30 Rest with
  "Sound muted", iPad Round 7 of 10 with the final-3-second "3". Deviations: Rest shows a fresh 1:30 (canvas
  1:34 of 2:00); the iPad shows the countdown digit "3" rather than "0:03"; watch status bars show the real
  simulator time because `simctl status_bar` has no watchOS support.
- Findings fixed during the run: `xcresulttool` exports attachments under UUID file names and keeps the
  attachment name in `suggestedHumanReadableName`; landscape iPad captures store portrait pixels with an
  orientation tag; the watch `timer.remaining` element exposes digits as its accessibility value; the round
  counter's numeric text transition needs ~0.8 s to settle before a capture.
- `Scripts/verify.sh` (2026-10-30 15:22–15:32 local, exit 0): swiftformat lint, swiftlint strict, 17 Python
  tests, 43 portable Swift tests, Debug/Release builds of both schemes, iOS native tests (43 unit, 6 UI;
  StoreScreenshotTests skipped by scheme) and watch native tests (43 unit, 8 UI; WatchStoreScreenshotTests
  skipped by scheme). Two strict-concurrency warnings surfaced in StoreScreenshotTests and were fixed; the UI
  test bundle recompiled warning-free afterwards.
