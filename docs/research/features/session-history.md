# Session history

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Needs product decision | iPhone, iPad (Apple Watch later) | Medium | [Stored settings](stored-settings.md) | Changes "no history" |

## Executive summary

Session history would keep a short log of the workouts you finish: the date, the mode, the setup and, for AMRAP, the rounds you counted. After today's AMRAP you could see "7 rounds" next to last week's "6 rounds", and start the same workout again from the log.

The problem is lost scores. FIT TMR already counts AMRAP rounds, but the count disappears when the athlete taps Reset. A CrossFit athlete who tracks AMRAP scores, or a lifter who wants to know whether they trained three times this week, must write it down somewhere else. Most dedicated training logs (Hevy, StrongLifts) and some timers (SmartWOD, Interval Timer ++) keep this kind of log.

Recommendation: **needs a product decision**. The README promises "no workout history". If the product owner lifts that promise, the engineering work is medium (about a week) on iPhone and iPad, using the store that already exists. The decisions are: what counts as a finished workout (Rest mode has no natural end), how long the log is kept, and whether Apple Health is the better home (see [HealthKit workout session](healthkit-workout-session.md) and [WorkoutKit export](workoutkit-export.md)).

The largest risk is scope creep. A log invites charts, streaks, notes, export and sync. Each one is a new product. FIT TMR is a timer; a short local log with no charts is the most we should build without new evidence.

## Design guidance

This is proposed design. Nothing is built.

- **Where it appears.**
  - Completion screen: one quiet line under the result, "Saved to history." Nothing to tap. The athlete is tired; do not ask a question here.
  - History list: a **History** button in the Presets sheet toolbar opens the list. Do not add a fourth button to the setup toolbar; the setup screen must keep START and the steppers large.
- **What counts as a session.**
  - EMOM and Intervals: recorded when the timer completes.
  - AMRAP: recorded when the timer completes, with the counted rounds.
  - Rest: has no end; it runs until Reset. Product decision: record on Reset after at least one full rest, with the number of sets, or do not record Rest at all.
  - Reset before completion: not recorded (proposal).
  - Very short sessions (for example, Reset during the 3-second lead-in) are never recorded. HIG (Workouts): "Discard extremely brief workout sessions."
  - A running or paused workout is never stored.
- **States.**
  - Empty: "No workouts yet." in the secondary grey `#A3A09A`.
  - List: newest first, grouped by day. Each row: time of day (Barlow 15, grey), mode name, summary in Barlow Condensed digits (for example "AMRAP · 15:00 · 7 rounds"). A work-tinted mark (orange `#FF6B1A`) may lead the row, but the mode is always written in text.
  - Row actions: tap to load the setup; a **Save as Preset** action creates a preset from the row; swipe or the **…** menu to delete one entry.
  - Delete all: one destructive button at the bottom of the list with a confirmation, because it cannot be undone.
  - Full log: the oldest entries drop off silently at a fixed cap (number to be decided). Do not show a warning.
  - Damaged stored entry: drop only that entry, show the rest.
- **Copy.** Short, verb first. Draft translations; a reviewer must check each one before it ships, and plural counts use each language's CLDR forms.

  | English | de | es | fr | it | ja | ko | pt-BR | ru | zh-Hans | zh-Hant |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | History | Verlauf | Historial | Historique | Cronologia | 履歴 | 기록 | Histórico | История | 历史记录 | 歷史記錄 |
  | No workouts yet. | Noch keine Workouts. | Aún no hay entrenamientos. | Aucun entraînement pour l’instant. | Ancora nessun allenamento. | ワークアウトはまだありません。 | 아직 운동 기록이 없습니다. | Nenhum treino ainda. | Тренировок пока нет. | 暂无训练。 | 尚無訓練。 |
  | Saved to history. | Im Verlauf gesichert. | Guardado en el historial. | Enregistré dans l’historique. | Salvato nella cronologia. | 履歴に保存しました。 | 기록에 저장했습니다. | Salvo no histórico. | Сохранено в истории. | 已存储到历史记录。 | 已儲存到歷史記錄。 |
  | Delete All | Alle löschen | Eliminar todo | Tout supprimer | Elimina tutto | すべて削除 | 모두 삭제 | Apagar tudo | Удалить все | 全部删除 | 全部刪除 |

  Reuse "Save Preset", "Delete" and the round-count plurals that are already in the catalog. Format dates and durations with Foundation styles.
- **Visual language.** Near-black `#0B0B0C` background, chalk `#F4F2EE` text, dark rows `#18181A`, orange for work, blue `#4DA3FF` only for rest values. Barlow for text, Barlow Condensed for digits. Rows at least 44 points high.
- **Accessibility.** Each row is one VoiceOver element that reads date, mode, duration in words and rounds ("AMRAP, 15 minutes, 7 rounds"). Swipe actions are mirrored in the **…** menu. The completion line is announced once, politely, after the completion cue; it must not interrupt the cue. Large text stacks the row content.
- **iPhone, iPad and Apple Watch.** iPhone and iPad share one list; iPad may show it in the sheet at a larger size. Apple Watch: not in the first version. A later watch log would be local to the watch and must not imply sync.
- **What not to do.**
  - No charts, streaks, badges, notes or export in the first version.
  - No prompt or form at the completion screen.
  - Do not call the log "Health" or imply Apple Health or Activity ring credit.
  - Do not record a session that was reset in the lead-in.
  - Do not sync the log; that is a separate decision.
- **Human Interface Guidelines.** [Workouts](https://developer.apple.com/design/human-interface-guidelines/workouts): "Provide a summary at the end of a session" and "Discard extremely brief workout sessions."

## Background

### What this feature enables

- **AMRAP score.** Gus does "Cindy", a 20-minute AMRAP, every month. He taps +1 after each round. Today he gets 14 rounds. In History he sees 13 rounds last month and 12 the month before.
- **Training frequency.** Hana, a lifter, uses Rest mode between sets. On Sunday she opens History and sees she trained three days this week.
- **Repeat a workout.** Ivan's coach set an Intervals workout last Tuesday. Ivan did not save it as a preset. He finds it in History and taps **Save as Preset**.

**How the Apple technology works.** History is app data; no system service is required. A small log can use the same JSON-in-`UserDefaults` store as [presets](presets.md). A longer log fits better in SwiftData, Apple's on-device object database, which supports queries and schema migration. Apple Health is a different store: it holds workouts that any app records with HealthKit, and it credits the Activity rings (see [HealthKit workout session](healthkit-workout-session.md)). App history stays inside FIT TMR and needs no permission. If history were synced through iCloud or shared, App Review guideline 5.1.1 data rules would apply.

### How other apps do it

- **Hevy (workout tracker).** The feature page says Hevy shows "your previous performance on any exercise you want to log while working out" in a PREVIOUS column, and you can tap a previous value to reuse it. The calendar page says Profile > Calendar shows workout history with "all workout days highlighted in blue", with "no period restriction". What works: the last result is shown at the moment it matters. What to copy: show the last AMRAP score for the same setup. What to avoid: streaks and multi-year views; FIT TMR is not a training log.
- **StrongLifts 5×5.** The help page lists History > List (every finished workout, newest first), History > Calendar (red circles on training days) and History > Notes. What works: a plain newest-first list. What to avoid: notes, which add text entry to a timer app.
- **SmartWOD Timer.** The App Store listing offers a "Workout log with calendar, notes and CSV export" and "Save your workouts to Apple Health." One review says the app cannot log sessions that do not use a clock, and that some saved workouts were lost. What to copy: a log tied to timer results. What to avoid: losing data; validate and keep entries independent.
- **Interval Timer ++ (Sunny Studio).** The listing says a calendar "shows your work/rest/repeat sessions", and version 4.1.0 added a weekly report. What works: sessions recorded with no extra input. What to avoid: reports and charts before people ask.
- **devbyjonni/Tabata (open source).** The README says the app "Tracks your completed workouts automatically using SwiftData." What to copy: automatic recording on completion. Note: the license is "Open for educational and portfolio use"; read for ideas only.

**Lessons for FIT TMR**

- Record automatically at completion; never ask the athlete to fill a form.
- The most useful number is the last result for the same workout, shown where the athlete starts it.
- A newest-first list is enough. Calendars, streaks, charts and export are separate products.
- Keep each entry independent so one damaged entry does not lose the log.

### Why we would do it

- AMRAP scores and finished workouts are lost at Reset today.
- The store from [stored settings](stored-settings.md) already exists; the work is a value type, a write at completion and a list.
- "Save as Preset" from history makes presets easier to build.

### Why we might not

- History changes the README product constraint ("no workout history"). The listing, privacy policy and support page must change too.
- Rest mode has no completion; any rule for it is a product choice.
- A log invites charts, export and sync. Each adds design, test and privacy work.
- Apple Health may be the better home for a log that people already review in the Fitness app.
- Guideline 5.1.1 applies if history is later synced or shared.

### How it fits FIT TMR today

- `TimerSession` (`FitnessTimer/Timing/TimerSession.swift`) knows the configuration and `countedRounds`, and its `status` becomes `SessionStatus.completed` when the timer ends. Reset sets `countedRounds` back to 0.
- `WorkoutStore` and `WorkoutLibrary` (`FitnessTimer/Persistence/`) store settings and presets.
- `WorkoutView` (`FitnessTimer/Features/WorkoutView.swift`) shows the completion screen.
- No history type or screen exists. A running or paused workout is never stored.

## Technical plan

Not designed in detail. Start only after the product decision.

### Changes to this repository

- `FitnessTimer/Domain/WorkoutRecord.swift` (new): a `nonisolated` `Codable`, `Sendable` value with id, finish date, `WorkoutConfiguration` and rounds. Decoding goes through the validated `WorkoutConfiguration` path.
- `FitnessTimer/Domain/WorkoutRecords.swift` (new) or a type in the same file: a capped, newest-first collection with lossy decoding, like `WorkoutPresets`.
- `FitnessTimer/Persistence/WorkoutStore.swift`: a new `WorkoutStoreKey` case and typed accessor.
- `FitnessTimer/Persistence/WorkoutLibrary.swift`: `record(_:)`, `deleteRecord(_:)`, `deleteAllRecords()`.
- `FitnessTimer/Timing/TimerSession.swift`: report a finished session (configuration, rounds, finish time) to an injected recorder when `status` becomes `.completed`. Do not let `TimerSession` know about storage details.
- `FitnessTimer/Features/HistoryView.swift` (new), opened from `PresetsView`.
- `FitnessTimer/Resources/Localizable.xcstrings`: new strings in all 11 languages.
- `README.md`, `AGENTS.md` and `Marketing/AppStore/` (listing, privacy policy, support): remove "no workout history" in the same change.

### Steps

1. Get the product decision: what is kept, the Rest-mode rule and the cap.
2. RED: in `FitnessTimerTests/TimerSessionTests.swift`, completion reports one record with the mode, configuration and `countedRounds`; Reset before completion reports nothing. GREEN: inject a recorder fake.
3. RED: in a new `FitnessTimerTests/WorkoutRecordTests.swift`, the collection keeps newest first, drops the oldest at the cap, and drops only a damaged entry on decode. GREEN: implement.
4. RED: a `FitnessTimerUITests` test (new file) that finishes a short Intervals workout, relaunches without the in-memory store, and finds the row by accessibility identifier. GREEN: build `HistoryView`.
5. Add a preview with `InMemoryWorkoutStore` in `FitnessTimer/Features/TimerPreviews.swift`.

### Verification

- Run `Scripts/verify.sh` and `swift test`.
- Finish a workout, relaunch, and confirm the record. Reset during the lead-in and confirm no record.
- Check the list at accessibility text sizes and in German and Russian.

## Research

### Platform availability

- SwiftData: iOS 17+, watchOS 10+. `UserDefaults`: all supported OS versions (minimum 26.0).

### Entitlements, capabilities and Info.plist keys

- None for local storage. CloudKit later needs the iCloud capability.

### App Review and policy notes

- Local history is not data collection. Guideline 5.1.1 applies only if history is later synced or shared.
- The privacy policy lists what the app stores; history must be added to that list.

### Open questions

- Which store holds history (JSON in `UserDefaults` or SwiftData), and how many entries are kept? Product and engineering decision; JSON is enough for a small cap.
- How is Rest mode recorded, if at all?
- Is Apple Health the better home for the log? See [HealthKit workout session](healthkit-workout-session.md) and [WorkoutKit export](workoutkit-export.md).
- Should the watch keep its own log later?

### Sources

Read on 2026-10-31:

- [Workouts, Human Interface Guidelines (Apple)](https://developer.apple.com/design/human-interface-guidelines/workouts)
- [Hevy: Track exercises (feature page)](https://www.hevyapp.com/features/track-exercises/)
- [Hevy: Gym consistency and calendar (feature page)](https://www.hevyapp.com/features/gym-consistency/)
- [StrongLifts: Workout and exercise history (help)](https://support.stronglifts.com/article/72-history)
- [SmartWOD Timer, App Store listing](https://apps.apple.com/us/app/smartwod-timer-wod-timer/id1248966041)
- [Interval Timer ++, App Store listing](https://apps.apple.com/us/app/id1327053127)
- [devbyjonni/Tabata (GitHub)](https://github.com/devbyjonni/Tabata)

Read for the earlier version of this document:

- [ModelConfiguration (Apple)](https://developer.apple.com/documentation/swiftdata/modelconfiguration)
- [WWDC25 291: SwiftData inheritance and schema migration](https://developer.apple.com/videos/play/wwdc2025/291)
- [App Review Guidelines 5.1.1](https://developer.apple.com/app-store/review/guidelines/)
