# Tasks

## Done
- [x] RED orchestration tests prove missing overlap and incomplete failure aggregation.
- [x] Implement independent platform jobs, isolated derived data, retained logs/results and explicit wait/status aggregation.
- [x] GREEN six process-boundary tests, full89 Python tests, formatting, strict lint, shell syntax, byte compilation and diff checks.
- [x] Document platform overlap, log locations and the remaining serial iOS bottleneck.

## Integration
- [x] Parent reviews/cherry-picks the isolated commit. The parallel jobs are in `Scripts/verify.sh` on main.
- [x] Run a real parallel native matrix once release delivery is complete; do not infer native success or a measured speedup from orchestration tests. Done on 2026-11-02: two full parallel `Scripts/verify.sh` runs exited 0 (721de1d in 10:08, 2fdc4de in about 10:24). Evidence: `plans/archive/code-review-cleanup/context.md`, Section B and C gates.
