# Watch UI redesign

## Intent
Make all four independent watch timers simpler, readable, and consistent with iOS. Delete replaced watch UI and stale references; do not archive implementations or retain compatibility scaffolding. Keep domain/session, foreground-only, audio and signing policies unchanged.

## Screens
- Native mode list and inline destination titles beside the back arrow.
- Setup rows open a focused editor with live bound values, 44-point minimum −/+ targets, mode-specific steps/bounds and Crown input. Back/Done retain edits.
- Preparation shows a large orange count. Running/paused screens show phase, time, round or imminent-transition caption, and an explicit four-point progress bar. Unlimited Rest work counts up without progress.
- Intervals use orange Work/blue Rest with contrasting text; other timers remain dark. Use available size and native safe areas; fixed primary controls receive their own layout space.
- Vertical Timer/Controls pages retain the active session. Provide explicit Controls and Back to timer buttons as touch alternatives. Pause/Resume remain visible; AMRAP Add Round and Start Rest remain on the timer.
- Controls contain sound, reset, AMRAP round removal and audio errors. Completion offers result, Go again and Edit workout.
- Use silent previews, semantic accessibility labels and size-driven fallback scrolling for content that cannot fit.

## Acceptance
- RED/GREEN regressions for editor navigation and value retention, minimum hit areas/edge taps, Crown bounds, timer/progress separation, session navigation, mode lifecycle and completion.
- Format/lint, portable/Python tests, Debug/Release and native iOS/watch unit/UI tests pass without disabled tests or warning suppressions.
- Inspect captures and run the watch UI suite on 40mm, 42mm and 49mm; exercise iPad as well as iPhone. Report physical-device checks separately.
- Default Cloud workflow runs required iOS/iPad and FitnessTimerWatch Test actions and Archive with distribution disabled, triggered by main changes and PRs to main. Verify actual remote results on the final implementation commit; no app publication is requested.
