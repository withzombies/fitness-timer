# Tasks

## Done
- [x] Save/reload Cloud External TestFlight delivery to both canonical groups; save/reload Internal delivery to canonical Internal Testers.
- [x] Enable internal group automatic distribution; preserve existing tester, four builds and previous group history; verify live group and build state.
- [x] RED–GREEN local auto-notification and both-group promotion; idempotently verify existing build42 without uploading again.
- [x] Run83 Python tests, formatting, strict lint and diff checks; update distribution documentation.

## External limitations
- Cloud compute quota prevents a new end-to-end Cloud run; saved settings are verified independently.
- External build42 awaits Apple Beta App Review. External Testers has zero members; public link remains disabled.
