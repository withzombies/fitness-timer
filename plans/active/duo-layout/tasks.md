# Tasks

## Excluded by user
- Distinct arbitrary tent angle: user said to skip it if it cannot be automated. Native presets and outer landscape are covered; no automated tests were skipped.

## Done
- [x] Study three primary sources and confirm the failing Duo viewport regression.
- [x] Delete forced-height/width-only sizing; fit setup, preparation, running and completion to available space.
- [x] Verify iPhone/iPad rotation layouts and the actual Device Hub matrix: all four modes in closed, partially open and fully open poses, four physical rotations each (48 combinations).
- [x] Add reusable pose regression covering every setup adjustment, primary-pane selection, pause/resume and no-scroll behavior.
- [x] Preserve paused AMRAP time/rounds across native display/fold changes; verify continuous timing after resuming and closing/reopening.
- [x] Verify real EMOM completion survives partial/outer display transitions with both completion controls visible.
- [x] Reproduce stale completion caption with a failing UI assertion; use saved configuration for active captions and pass focused UI/unit regressions, including Duo.
- [x] Verify current icon assets remain opaque 1024×1024 RGB; preserve asset changes.
- [x] Final `Scripts/verify.sh` exit 0 after caption fix: strict lint/format, 17 Python tests, 42 portable Swift tests, 44 native unit tests per platform, Debug/Release builds, 10 iOS UI tests and 8 watch UI tests.
