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
- [x] Commit/push the original verified source (`1ce9a29`); retain exact Cloud evidence in ignored audit artifacts.

## Follow-up

- [ ] Inspect Cloud results for the corrected commit and reduced matrix. Local success does not prove Cloud success; remaining process/query failures require fresh Cloud evidence.

## Build 127 — Now

- [x] Inspect exact iPad wheel evidence; record all three SE failures. Detailed SE artifact remains unavailable after a bounded 15-minute watch.
- [x] Correct the confirmed wheel settlement budget; five focused iPad tests and full clean-SE suite pass. No assertions/test cases removed.
- [ ] Commit/push the verified follow-up and check the next exact Cloud revision.
- [ ] Retrieve missing Cloud SE recordings and identify causes before changing layout tests.
- [ ] Consider test session cleanup to avoid leaving Live Activities on reused local simulator bases; retain production activity behavior.
