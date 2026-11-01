# Help, About FIT TMR and TV hint on the setup screen

The Help and Privacy (i) button was hidden in the Presets sheet. It is now on the setup toolbar, next to Presets.
The info screen describes what FIT TMR is for, shows the app version, lets people email feedback, and explains how
to put the timer on a TV with Screen Mirroring. The setup screen itself gets no AirPlay icon or hint: both were
removed earlier because they looked bad (`plans/active/external-display/tasks.md`).

Owner decisions (2026-11-01):
- Watch: About text and the public pages only. No feedback link, no TV section.
- Feedback: a `mailto:` link plus the address as visible text with a Copy action.
- Version: shown in About and pre-filled in the email body with the build and OS version.
- Translations: idiomatic in each language, with Apple's own names for Control Center and Screen Mirroring.

Acceptance: `help.open` sits above the mode picker on every phone size and language; the sheet shows About, version,
feedback, TV (iOS 27+) and the pages, and closes with Done; Presets no longer has the button; the watch shows About
and the pages only; the feedback URL is RFC 6068 encoded (unit-tested).
