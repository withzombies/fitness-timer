# Tasks

## Done

- [x] Retrieve the complete 52 issue records (31 were initially visible) and retain observed test/device failures in failures.md.
- [x] Reproduce and fix the iPad mode hit-target defect with unchanged strict assertions.
- [x] Stabilize single-workout control/preset checks with the existing injected frozen clock; retain timed-transition checks.
- [x] Fix lazy List scrolling and verify the exact failing Help flow plus accessibility Preset on SE 3.
- [x] Narrow enabled Cloud matrices to one SE 3, one iPad Air M3 and one 42 mm Watch, keeping full tests required.
- [x] Disable both Internal TestFlight workflows; make External automatic for branch pushes/tags and Defaults manual-only.
- [x] Save and read back workflow settings; document unresolved simulator/automation issues separately.

## Now

- [x] Finish the complete iOS suite after the scrolling change; retain Watch/Debug/Release/source-check evidence.
- [x] Review the scoped changes and local verification evidence.
- Integration: commit and push the verified source; retain the exact revision and subsequent Cloud run in the ignored audit artifacts.

## Follow-up

- [ ] Inspect Cloud results for the corrected commit and reduced matrix. Local success does not prove Cloud success; remaining process/query failures require fresh Cloud evidence.
