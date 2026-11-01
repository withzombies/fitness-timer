# Context

- Request (2026-10-31): rewrite every planned feature document with more background (what the feature enables, how other people do it, why we would do it); split documents with more than one feature; put a strong executive summary and design guidance at the top; update the summary and tracking documents.
- Base: local `main` at `99b2f50`. The remote `main` was older (`4ab56a7`).
- An earlier attempt on branch `worktree-agent-af7e6753aa169dbcc` (not merged) split five documents and added a Background section. It sits on top of three unmerged `feature/watch-double-tap` commits. This work reuses its document text but not its branch.
- `external-display.md` on `main` is newer than the copy on that branch (commit `dc9885d` removed the AirPlay picker). The `main` copy is the source.
- Watch Double Tap is built on branch `feature/watch-double-tap` and is not merged to `main` (checked with `git merge-base --is-ancestor 81876b0 main`).
- Archived plans under `plans/archive/` link to the old file names (`haptics-spoken-cues.md`, `persistence-presets.md`). They are historical records and stay unchanged.
- Visual language for design guidance: `FitnessTimer/Features/TimerTheme.swift` (colours, Barlow fonts, button style) and the design canvas recorded in memory.

## Evidence (2026-10-31)

- 32 feature documents plus the README. A heading-order and link check found 0 problems. No document links to the deleted `not-recommended.md`.
- Each "How other apps do it" section names three or more public examples that were read on 2026-10-31. Sources that could not be read again were removed or marked "not re-read". `intervaltimer.com` (Seconds) returned HTTP 429, so Seconds facts come from its App Store listings.
- Facts corrected during the rewrite include: `UIApplicationSupportsMultipleScenes` is `true`; `setForeground` is called from `FitnessTimerApp.swift`; the presets button moved to a toolbar above the modes (`99b2f50`); the watch restores haptics as well as sound; planned intent names changed to `Start/Pause/ResumeTimerIntent` to avoid App Intents protocol names; the Live Activities test value for Intervals at 35 s is +28 s.

## Follow-ups found, not done here

- Root `README.md` still says the presets button is "next to START"; `99b2f50` moved it.
- `plans/active/external-display/tasks.md` lists the TestFlight note as not committed, but `TestFlight/WhatToTest.en-US.txt` already has the TV paragraph.
- Draft translations in design-guidance tables need native review before any string ships.
- The project has no `InfoPlist.xcstrings`, so usage descriptions (for example AlarmKit) cannot be localized yet.
- Branch `feature/watch-double-tap` skips a UI test on the simulator; resolve before merge.
