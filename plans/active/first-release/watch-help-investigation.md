# Watch Help reachability investigation

Read-only investigation of `.build/Results/WatchHelpLinksGreen.xcresult` and `.build/cloud-distribution/watch-help-links-green.log`. No production/test sources, simulator state, UI, services or processes were changed by the investigation agent.

## Observed failure

`WatchHelpLinksTests.testSupportAndPrivacyAreReachableFromModeSelection` swipes the application once immediately after launch, then fails waiting three seconds for `help.open`. Launch starts14:15:39.250; the swipe begins at test+3.68s; its synthesized event is recorded14:15:43.376. Help remains absent at test+7.25s.

The failure AX hierarchy in `.build/cloud-distribution/watch-help-failure/23E6619E-65C1-4875-B02F-87A2329C8404.txt` shows the native CollectionView187×223 with EMOM at y56, AMRAP at112 and Rest at168. This is the top-of-list position; the fifth Help row has not entered the accessibility tree. The source explicitly declares Help after the four mode rows, outside their ForEach.

The pre-swipe snapshot A355... contains only the application with no children. This can be a shallow gesture-target snapshot and does not independently prove loading was incomplete. The synthesized event drags x93.5 from y211.5 to11.5. Extracted movie frames show Apple launch logo then black, offering no visual proof that a rendered list scrolled. These artifacts do not establish a product row omission or an application crash.

## Comparable repository implementations

Read `WatchLanguageLayoutTests.swift` fully: waits for `mode.emom` before scrolling, uses at most three swipes until a lower lazy row exists, then asserts its complete frame is on screen and hittable. Read the relevant mode/start scrolling paths in `WatchWorkoutTests.swift` and `WatchStoreScreenshotTests.swift`: both scroll when a target is not hittable. The new test assumes one application gesture is sufficient without checking initial list readiness or scroll progress.

## Primary-source study

Read the complete Apple documentation pages for [swipeUp](https://developer.apple.com/documentation/xcuiautomation/xcuielement/swipeup()), [waitForExistence](https://developer.apple.com/documentation/xcuiautomation/xcuielement/waitforexistence(timeout:)), and [Picking container views](https://developer.apple.com/documentation/swiftui/picking-container-views-for-your-content), including their supplied Markdown versions. A swipe sends a gesture; it does not promise to reveal a named element. Existence waiting only polls existence. SwiftUI List rows load lazily and the List scrolls intrinsically.

## Minimal falsifiable correction

Use the established bounded test pattern: first wait for the initial EMOM row, then scroll the native collection while Help does not exist or is not hittable, with a small finite bound. Retain the final Help existence/hit checks and all three exact destination-value assertions. If it still fails, record row positions after each gesture to distinguish no progress from insufficient travel. No product change or longer passive Help timeout is justified yet. Startup timing and lazy-row loading are candidate causes; the exact reason the first gesture did not advance the list remains unproven.
