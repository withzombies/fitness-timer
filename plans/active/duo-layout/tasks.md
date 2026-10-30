# Tasks
## Remaining device validation
- [ ] Preserve an active paused session across native fold/display transitions; check completed-screen transitions and a distinct tent angle. Device Hub became inaccessible again after the successful matrix; waiting for the Mac to be unlocked and the Duo window reopened.
## Done
- [x] Inspect code, matching Duo runtime and initial inner-display capture; research three primary sources.
- [x] Confirm failing viewport regression on Duo.
- [x] Delete forced-height/width-only sizing; fit setup, preparation, running and completion to available space.
- [x] Fresh iPhone/iPad rotation layout suites: 3 tests each, 0 failures.
- [x] Fresh Duo iOS unit/UI and Debug/Release gates: all 9 UI tests passed.
- [x] Full `Scripts/verify.sh` exit 0: strict format/lint, portable/Python/native unit tests, Debug/Release, iOS/watch UI suites.
- [x] Actual Device Hub matrix: closed, partially open and fully open, four physical rotations each; all four modes per configuration (48 combinations), 0 failures.
- [x] Add reusable pose regression with all setup adjustment bounds/value checks, primary-pane selection, pause/resume and no-scroll checks.
- [x] Follow-up full verification exit 0: 10 iOS UI and 8 watch UI tests, both platform unit/build gates, portable/Python tests, strict lint/format. Final pose test attachment revision rebuilt and passed on Duo.
