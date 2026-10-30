# Tasks
## Remaining device validation
- [ ] Actual Duo inner portrait and folded/tent/outer transitions: Device Hub has no accessible window (`cgWindowNotFound`). Duo's inner display stays landscape during XCTest portrait requests. Report this limit explicitly.
## Done
- [x] Inspect code, matching Duo runtime and initial inner-display capture; research three primary sources.
- [x] Confirm failing viewport regression on Duo.
- [x] Delete forced-height/width-only sizing; fit setup, preparation, running and completion to available space.
- [x] Fresh iPhone/iPad rotation layout suites: 3 tests each, 0 failures.
- [x] Fresh Duo iOS unit/UI and Debug/Release gates: all 9 UI tests passed.
- [x] Full `Scripts/verify.sh` exit 0: strict format/lint, portable/Python/native unit tests, Debug/Release, iOS/watch UI suites.
