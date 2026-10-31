# Native Duo matrix verification

On 2026-10-31, all twelve native preset/rotation cases passed the unchanged
`PoseLayoutTests.testEveryModeFitsCurrentPose` test: 48 mode combinations, zero
failures and zero skips. Every case configures all four modes, exercises both
stepper directions, checks control bounds and hit testing, starts the real timer,
waits for Work, pauses, verifies pinned controls and time preservation while
swiping, resumes and resets.

Device: dedicated `Fitness Timer Duo Verification`,
`C522EB99-F4D8-4BC0-8DD3-373C32B2F79E`, native iPhone Duo device type and special
iOS 27.2 runtime `24B91016s`. The tested app was built in `.build/PhaseValidation`
from the `6c56f59` source before the subsequent language additions. Those later
commits are covered separately by the final complete verification snapshot.

Used Device Hub's actual Closed, Partially Open, Open and Rotate Right controls.
Each native state was selected before launching the test; there was no concurrent
Device Hub interaction while XCTest exercised the app. Rotation names below
describe the clockwise quarter-turn sequence from the original Closed portrait
pose, rather than assuming a UIDevice orientation enum value. Generic resizing
and XCU orientation assignment were not substituted for native presets.

All results are under `.build/Results/`; each contains four retained mode/layout
attachments. `DuoClosedFresh` is the initial portrait case.

| Preset | Rotation | Result bundle | Result |
| --- | --- | --- | --- |
| Closed | 0° | DuoClosedFresh.xcresult | Passed |
| Closed | 90° | DuoClosedLandscapeRight.xcresult | Passed |
| Closed | 180° | DuoClosedUpsideDown.xcresult | Passed |
| Closed | 270° | DuoClosedLandscapeLeft.xcresult | Passed |
| Partially Open | 0° | DuoPartialPortrait.xcresult | Passed |
| Partially Open | 90° | DuoPartialLandscapeRight.xcresult | Passed |
| Partially Open | 180° | DuoPartialUpsideDown.xcresult | Passed |
| Partially Open | 270° | DuoPartialLandscapeLeft.xcresult | Passed |
| Open | 0° | DuoOpenPortrait.xcresult | Passed |
| Open | 90° | DuoOpenLandscapeRight.xcresult | Passed |
| Open | 180° | DuoOpenUpsideDown.xcresult | Passed |
| Open | 270° | DuoOpenLandscapeLeft.xcresult | Passed |

Machine-read summaries and all 48 exported layout attachments are in
`.build/native-migration/duo-matrix-results.json` and `duo-matrix-attachments/`.
Viewport evidence confirms actual differing regions: Closed 466 × 678 / 678 × 466;
Partially Open approximately 455.67 × 669 / 669 × 455.67; Open 951 × 669 / 669 × 951.

The earlier interleaved manual-gate experiments failed and are not counted as
passing evidence. See `duo-phase-case-investigation.md`; a general production
casing defect was not established, and no production workaround, retry, longer
timeout, disabled assertion or test-plan exclusion was added. The approved manual
tent-angle exclusion remains; no physical hinge-angle validation is claimed.
