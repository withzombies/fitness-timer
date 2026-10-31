# Cloud rotation hit-testing investigation

Default15 on `41b69e8` fails only `LaunchTests.testRotationPreservesPausedSession()` line125 on iPad mini6 and iPhone16ProMax. The earlier stale-PID launch failure does not recur. This is a separate test synchronization defect.

## Artifact proof

Both failed xcresults were downloaded and their diagnostics exported under `.build/cloud-distribution/launch-research/default15-{mini,promax}/`. Test activity trees and screen recordings are stored alongside those directories; original artifacts are under `.build/cloud-distribution/artifacts/PhoneDefault15-iOS-{81976669-adfa-4438-babb-39c144bdaf25,12c02917-2892-4995-9ff4-de2261ac61b7}/`.

| Destination | Orientation being requested | Setter returns | Hit-test query | Observed presentation geometry |
| --- | --- | --- | --- | --- |
| iPad mini6 | Portrait Upside Down |08:49:29.821|08:49:29.905|Native Resume frame346×72 transforms to1.83×353.41 points; hit point is invalid|
| iPhone16ProMax | Landscape Left |08:49:33.532|08:49:33.629|Native Resume frame390×52 transforms to363.16×151.39; oriented frame has negative origin and hit point is invalid|

The iPad screen recording at8.4seconds visibly captures the entire app midway through a3D rotation, with wallpaper exposed around its rotating edges. Inspection frame: `.build/cloud-distribution/launch-research/default15-mini-all-attachments/frame-0.png`.

Thus the failed assertion queries the in-flight presentation transform only84–97milliseconds after the orientation setter returns. It does not demonstrate settled control clipping or lost session state. The pause/time assertions preceding hit testing pass.

The existing stronger `LayoutTests.testRotatingPausedWorkoutsPreservesTimeAndRounds()` waits for stable actual viewport geometry and passes on all destinations. The same unmodified Launch test passes all eight Internal14 destinations. These results reinforce the transition race interpretation; the frame and recording are the direct evidence.

## Grounded minimal correction

Inspect `FitnessTimerUITests/LayoutTests.swift`'s private `rotate(_:in:)`, `FitnessTimerUITests/LaunchTests.swift:114`, and `FitnessTimerUITests/LayoutAssertions.swift`.

Extract the existing stable-viewport helper into the shared XCTestCase extension and use it in both test classes. Keep its five-second bound and actual-frame checks. Preserve every pause, time, rounds, visibility and hit-testing assertion. Do not add sleeps, retry-on-failure, expected failures, skips, fixed screen dimensions or device-name branches. Verify the existing Cloud failing case and stronger layout regressions after the shared helper is adopted.

No source or configuration was changed by this read-only investigation. The root agent owns the correction and verification.
