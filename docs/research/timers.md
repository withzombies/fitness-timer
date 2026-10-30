# Timer research

Reviewed public guides completely before implementation; these are product behavior references, not claims of access to proprietary source code.

| Reference | Useful pattern | Application here |
| --- | --- | --- |
| [SmartWOD](https://smartwod.app/wod-timer) | Select a format, set times, start offline | Four focused modes and minimal setup |
| [Seconds](https://www.intervaltimer.com/app) | Large targets, phase colors and cues alongside music | Readable workout screen, explicit text labels, mixed audio |
| [GRIT web timer](https://gritwod.app/online-timer/) | Phase controls and time derived from timestamps | Monotonic deadlines and no callback-counting drift |

The user selected a three-second initial lead-in, beeps at 3/2/1, transition tones, and warning seconds within existing intervals. Unlike GRIT's final-rest behavior, this app finishes after the last work interval. Foreground-only playback and screen-awake behavior are the initial scope.

Apple's [Duo design guide](https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo) recommends size classes, safe areas, native navigation and stable functionality across poses. Its [preparation talk](https://developer.apple.com/videos/play/tech-talks/111461/) requires the newer SDK for full-screen Duo support. The toolchain was upgraded from Xcode 26.6 to 27.2 RC during implementation. The app compiles its ArrangementView path with that SDK; full pose validation still requires a compatible Duo simulator runtime.
