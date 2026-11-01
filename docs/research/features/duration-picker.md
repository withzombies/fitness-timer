# Duration wheel for manual time entry

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Built on branch `worktree-duration-picker`, not merged | Do | iPhone, iPad | Small | — | None |

## Executive summary

An athlete taps the work time and turns two wheels, minutes and seconds, to 1:30. They do not type "90" or count seconds in their head.

Today the setup sheet asks for a number of seconds on a number pad. A coach who wants a 1:30 EMOM must convert it. A typing mistake or an empty field blocks START with an error. The ± buttons are fast for small changes, but slow for a large one, such as a 20-minute AMRAP from the 10-minute default. Every iPhone and iPad user who edits a time has this problem.

We recommend this change. It is small, needs no new permission or target, and uses the standard iOS wheel that people already know from the Clock app. The wheels set any second in every mode, finer than the ± buttons, and cannot go outside the field's limits, so a setup can never be invalid. That lets us delete the error messages and the disabled START state.

The largest risk is that wheels do not grow with large accessibility text. The ± buttons on each card stay, and they work at every text size.

## Design guidance

- **Where it appears.** In the sheet that opens when a person taps a value on the setup screen (Every, Time cap, Work, Rest, Rounds). The ± buttons on the cards keep their coarser step (5 or 15 seconds, or 1 minute for AMRAP) for quick changes; the wheels are for exact values. The sheet keeps the half-height size, so the setup stays visible behind it.
- **Layout.** A large readout of the value at the top, in Barlow Condensed digits, chalk `#F4F2EE` on the near-black `#0B0B0C` sheet. Under it, the wheels. A colon between the minute and second wheels. A caption under each wheel: "Minutes", "Seconds". **Done** at the top right, as today.
- **States, by field:**

| Field | Minute wheel | Second wheel | Limits |
| --- | --- | --- | --- |
| EMOM Every | 0–10 | 05–59 at minute 0, 00 at 10 | 0:05 to 10:00 |
| AMRAP Time cap | 0–60 | 05–59 at minute 0, 00 at 60 | 0:05 to 60:00 |
| Intervals Work and Rest | 0–10 | 05–59 at minute 0, 00 at 10 | 0:05 to 10:00 |
| Rest mode Rest | 0–15 | 05–59 at minute 0, 00 at 15 | 0:05 to 15:00 |
| Rounds (EMOM, Intervals) | one wheel, 1–99 | — | 1 to 99 |

- **± after a wheel edit.** A value between steps goes to the next step in the button's direction: from 0:23 in Intervals, + gives 0:25 and − gives 0:20.
- **Values outside the limits.** Every time starts at 0:05 (owner decision, 2026-11-01). The second wheel lists only the seconds inside the limits for the selected minute, so a person cannot pick 0:04 or 10:05, and the wheels always show the stored value. If a minute change leaves the limits (1:03 turned to minute 0), the value moves to the nearest limit (0:05). There is no error text. On build 82 the wheel offered every second and the app silently kept 0:15, which looked broken.
- **Copy.** Two captions. "Seconds" already has a reviewed translation. "Minutes" is new:

| English | de | es | fr | it | ja | ko | pt-BR | ru | zh-Hans | zh-Hant |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Minutes | Minuten | Minutos | Minutes | Minuti | 分 | 분 | Minutos | Минуты | 分钟 | 分鐘 |
| Seconds (existing) | Sekunden | Segundos | Secondes | Secondi | 秒 | 초 | Segundos | Секунды | 秒数 | 秒數 |

- **Accessibility.** Each wheel has a VoiceOver label ("Minutes", "Seconds", or the field name for rounds). VoiceOver users swipe up or down to change it. The readout speaks the value in words ("1 minute, 30 seconds"), not "1:30". Large accessibility text: the ± buttons on the setup cards stay reachable. Hardware keyboards can type into a wheel.
- **iPhone, iPad and Apple Watch.** iPhone and iPad use the wheel sheet. Apple Watch keeps its Digital Crown editor, which steps in the ± increments with a haptic tick.
- **What not to do.** Do not use a slider: Intervals has 120 positions, about 3 points for each step on a phone, and a sweaty thumb cannot hit 0:20. Do not give the wheels the ± step: the owner wants the editor finer than the buttons. Do not add an hours wheel. Do not remove the ± buttons.
- **Human Interface Guidelines:** [Pickers](https://developer.apple.com/design/human-interface-guidelines/pickers).

## Background

### What this feature enables

- A coach sets up a 1:30 EMOM for a class. They tap Every, turn the minute wheel to 1 and the second wheel to 30, and tap Done.
- An athlete sets a 20-minute AMRAP. They turn one wheel from 10 to 20 instead of pressing + ten times.
- A Tabata athlete sets 0:20 work and 0:10 rest. Each wheel lands exactly on the value.

**How the Apple technology works.** A *wheel picker* is a scrolling column of values. iOS shows several values and highlights the one in the middle. A duration needs two wheels side by side. Apple's countdown picker shows only hours and minutes, so FIT TMR puts two standard SwiftUI wheels next to each other.

### How other apps do it

- **Apple Clock timer and the iOS countdown picker.** Apple's guidance describes the countdown mode as hours and minutes, up to 23:59. It recommends "less granularity when specifying minutes", with an interval that divides 60. *What works:* familiar wheels and coarse steps. *What to avoid:* it has no seconds, which a workout timer needs.
- **DurationPicker (open-source, mac-gallagher).** A replacement for the iOS countdown picker. It has a minutes-and-seconds mode, a separate step for each column (for example, seconds in steps of 30), and a minimum and a maximum duration. *What works:* the same model as FIT TMR's fields. *What to copy:* one step for each column, and clamp to the limits.
- **SAP Fiori DurationPicker (open source).** A SwiftUI duration picker with hour, minute and second columns. *Lesson:* a large design system uses wheels for durations too.
- **Sliders in design-system guidance.** The City of Calgary design system says to use a text input when the exact value matters. The U.S. Web Design System says to use a time picker with fixed steps. *Lesson:* a slider suits an approximate value, not an exact interval.
- **Fitness timer apps (SmartWOD, Seconds, Best Interval Timer).** Their App Store pages say "set the time" or "drag to select duration", but do not show the control. We did not verify their UI, so we do not copy from them.

**Lessons for FIT TMR**

- Use two wheels; the owner chose 1-second seconds in every mode so the editor is finer than the ± buttons.
- Clamp to the limits in the control, so no error message is needed.
- Keep a fast small-change control (the ± buttons).

### Why we would do it

- People think in minutes and seconds, not in seconds.
- An invalid setup becomes impossible, which removes an error state and a disabled START button.
- Standard SwiftUI controls with free VoiceOver and keyboard support.

### Why we might not

- Wheels do not grow with Dynamic Type. The ± buttons cover this.
- A person who typed fast on the number pad loses that. A hardware keyboard can still type into a wheel.
- A 60-row seconds wheel needs a longer flick than a 4-row one; the ± buttons stay for coarse changes.

### How it fits FIT TMR today

- `FitnessTimer/Features/WorkoutSetupView.swift` shows the setup cards with ± buttons and the editor sheet with a number-pad text field.
- `FitnessTimer/Domain/WorkoutDraft.swift` keeps the values as text, and `WorkoutField.range(for:)` and `step(for:)` set each field's limits and step.
- `FitnessTimerWatch/WatchFieldEditor.swift` already edits with the Digital Crown, in the ± steps.

## Technical plan

1. Add shared helpers on `WorkoutField`: the minute choices, `clamped(_:for:)` that keeps any second inside the range, and `stepped(_:direction:for:)` that moves the ± buttons to the next step in their direction. Test them first for every mode.
2. Add `FitnessTimer/Features/DurationWheel.swift` (iPhone and iPad only; listed in the watch target's membership exceptions). Use it in the editor sheet instead of the text field. Add "Minutes" to the String Catalog. Change the UI tests from typing to `adjust(toPickerWheelValue:)`, and delete the test for an empty field, which can no longer happen.
3. Store the draft as whole numbers and clamp values that come from storage. Delete the text accessors, the range error messages and the disabled START state on iPhone and Apple Watch.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, `Scripts/tests/test_source_strings.py`, and `Scripts/verify.sh`.
- In the simulator: open each mode's editor; Rest at minute 0 starts at 05; 1:03 turned to minute 0 shows 0:05; VoiceOver adjusts each wheel; the ± buttons work at the largest accessibility text size.

## Research

### Platform availability

- SwiftUI `Picker` with `.pickerStyle(.wheel)`: iOS 13 and later. The minimum is iOS 26.
- XCUITest `XCUIElement.adjust(toPickerWheelValue:)` drives a wheel in UI tests.

### Entitlements, capabilities and Info.plist keys

- None.

### App Review and policy notes

- None.

### Open questions

- Resolved 2026-11-01: the seconds wheel uses 1-second steps in every mode; the ± buttons keep their step.

### Sources

- [HIG: Pickers (Apple)](https://developer.apple.com/design/human-interface-guidelines/components/selection-and-input/pickers), read through the [apple-dev-mcp mirror](https://app.unpkg.com/apple-dev-mcp@2.1.9/files/content/universal/pickers.md) because the Apple page renders with JavaScript
- [UIDatePicker.minuteInterval (Apple)](https://developer.apple.com/documentation/uikit/uidatepicker/minuteinterval)
- [mac-gallagher/DurationPicker](https://github.com/mac-gallagher/DurationPicker)
- [SAP Fiori DurationPicker](https://sap.github.io/cloud-sdk-ios-fiori/fioriswiftui/Structs/DurationPicker.html)
- [City of Calgary: Range slider](https://summit-prd.calgary.ca/components/text-and-data-overview/range-slider.html)
- [U.S. Web Design System: Time picker](https://designsystem.digital.gov/components/time-picker/)
- [Jolla: use a time wheel for intervals](https://together.jolla.com/question/32401/idea-use-a-time-wheel-for-time-interval-selection-everywhere)
- [SwiftUI multi-component pickers](https://mehmetbaykar.com/posts/swiftui-picker-multi-component/)
- App Store listings (UI not verified): [SmartWOD Timer](https://apps.apple.com/ky/app/app/id1248966041), [Seconds Pro](https://apps.apple.com/py/app/seconds-pro-interval-timer/id363978811?l=en-GB), [Best Interval Timer](https://apps.apple.com/us/app/id1514625587)
