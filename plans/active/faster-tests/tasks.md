# Tasks

## Done
- [x] Remove routine screenshots and code coverage.
- [x] Fast UI test clock (`ScaledTimerClock`, `makeTimerClock`) with unit tests.
- [x] Split rotation, lifecycle and per-language classes; skip upside-down rotation on iPhone.
- [x] Parallel testing in the plans and `verify.sh`, with orchestration tests; one watch worker.
- [x] Waits for settled layout, Pause after Start, and lazy watch rows.
- [x] README rewrite, `docs/app-behavior.md` and AGENTS.md test rules.

## Remaining
- [ ] One fully green parallel `Scripts/verify.sh` run with the 15 s settling waits (run 6 was stopped). Record the
      wall time; the earlier parallel runs took 373–493 s against the 1,213 s baseline.
- [ ] Optional: try `WATCH_UI_TEST_WORKERS=2`, because the watch (446 s) is now the long pole.
- [ ] Prove that `Scripts/store_screenshots.sh` still works, with `STORE_OUTPUT_DIR` set to a temporary folder.
