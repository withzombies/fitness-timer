# App Store assets, app icons and missing visual assets

## Goal

Ship the FIT TMR app icon (iOS/iPadOS and watchOS), an accent color and a dark launch screen,
and generate the App Store screenshots from real simulator captures composed into the frames of the
FIT TMR design canvas (claude.ai artifact `0b1d4a81-9202-4fc8-8723-4d85053f6061`).

## Approach

1. Icon sources are SVG copies of the canvas `FitTmrMark` component in `Design/Icons/`; `python3 Scripts/store_assets.py icons`
   renders them with headless Chrome (SVG `textLength` support) and strips alpha with ImageMagick into the
   single-size 1024 px AppIcon sets under `FitnessTimer/Assets.xcassets` and `FitnessTimerWatch/Assets.xcassets`.
   The iOS catalog is outside `FitnessTimer/Resources` because the watch target compiles that folder too.
2. `FitnessTimer.xcodeproj/project.pbxproj` sets the accent color name, replaces the generated white launch screen with the
   `LaunchBackground` color, and adds the `FitnessTimerStore` / `FitnessTimerWatchStore` test plans in the shared
   schemes. They select only the screenshot capture tests; the verification test plans skip them.
3. `FrozenTimerClock` (launch argument `-storeScreenshotElapsedSeconds N`) jumps a running workout to the
   designed moment on the first tick and holds it, so captures show exact digits and the tests assert them.
4. `StoreScreenshotTests` and `WatchStoreScreenshotTests` capture `store-<id>` attachments;
   `Scripts/store_screenshots.sh` runs them on iPhone 17 Pro Max, iPad Pro 13-inch (M5) and Apple Watch
   Series 12 (46mm), exports with `xcresulttool export attachments`, and `Scripts/store_assets.py compose`
   renders the canvas `StoreShot` template (ported to `Design/Store/template.html`) around the captures.
5. Outputs are committed under `Marketing/AppStore/` with the listing copy; `test_store_outputs.py` guards
   slot sizes and the absence of alpha channels.

## Decisions

- Commit the generated screenshots (user choice) so a release has them in hand.
- Frozen clock over real-time waits (user choice) for exact digits.
- Watch slot: Series 12 (46mm), 416×496 (user choice).
- Flat PNG icon; Icon Composer layers are out of scope.
- Rest shot shows a fresh 1:30 recovery instead of the canvas' 1:34 at 2:00: the app defaults to 90 s and a
  frozen clock cannot advance after Start Rest. Listing copy says 90 seconds to match the app.
