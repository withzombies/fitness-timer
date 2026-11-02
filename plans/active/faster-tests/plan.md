# Faster verification, no routine screenshots, standard README

1.0.0 is in App Review, so store screenshots are no longer needed on every run, and the 20-minute local gate slowed
every change. The aim is to make `Scripts/verify.sh` much faster without weakening any check: run UI test classes in
parallel, remove real-time waiting and repeated no-op work, and stop saving screenshots. Also rewrite README.md
to a standard layout that covers distribution.

Owner decisions (2026-11-01): trim and split the rotation tests; add a test-only fast clock; automatic iOS worker
count. Evidence later changed the watch default to one worker.

Acceptance: the full `Scripts/verify.sh` passes on both platforms with no failures, and no test is skipped (the
watch plan leaves out the device-only Double Tap tests). The wall time is well below the 20 min 13 s baseline. No
verification test saves screenshots, and the README follows a standard layout.
