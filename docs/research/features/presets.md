# Presets

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Done 2026-10-31 | Do | iPhone, iPad | — | [Stored settings](stored-settings.md) | None (it removed the old "no saved presets" statement) |

## Executive summary

A preset is a named workout that you save once and start again with one tap: "Tabata 20/10 × 8", "Heavy rest 2:30", "Class EMOM 12". On iPhone and iPad you save the current setup under a name, then load it, start it, rename it or delete it.

Many athletes and coaches repeat a few fixed formats. [Stored settings](stored-settings.md) keep only the last setup of each mode, so a person with two Intervals workouts had to change the steppers every time they switched. Presets solve this for the athlete who trains the same week after week and for the coach who reuses class formats.

Presets shipped on 2026-10-31 on iPhone and iPad. They are kept on the device only. Apple Watch has no preset screen, and the phone does not send presets to the watch. Presets were a product decision because the README once promised "no saved presets"; that statement is gone.

The next decisions are about reach, not about the list itself. Should presets reach the wrist ([preset sync](preset-sync.md)), the Home Screen ([widgets](widgets.md)), Control Center ([controls](controls.md)) or Siri ([App Intents](app-intents-siri.md))? Each of those needs presets in a shared container first.

The largest risk today is accidental loss. Delete acts at once, with no confirmation and no undo. One preset is cheap to make again, so this is acceptable now, but it must change if presets ever sync, because a delete would then remove the preset on every device.

## Design guidance

This section describes the shipped design and the rules for future changes. Source: `FitnessTimer/Features/PresetsView.swift` and `FitnessTimer/Features/WorkoutSetupView.swift`.

- **Where it appears.** A bookmark button (56 × 56 points, outlined, VoiceOver label "Presets") on the setup screen only. In most windows it leads a toolbar row above the mode picker; the sound and haptics buttons trail on the same row, so START gets the full width. In short, wide windows (a phone in landscape) the bookmark, the mode picker and the cue buttons share one row. With accessibility text sizes the toolbar stays a separate row. The button opens a sheet titled **Presets**.
- **Sheet layout.** A native list on the near-black background (`#0B0B0C`) with dark rows (`#18181A`) and chalk text (`#F4F2EE`). Orange (`#FF6B1A`) is the tint. Top left: Help and Privacy. Top right: **Done**.
  - Section 1: **Save current setup** with a plus icon. The footer shows what will be saved, for example "EMOM · 1:00 × 10".
  - Section 2, header **Saved**: one row per preset, sorted by name.
- **States.**
  - Empty: "No presets yet." in the secondary grey (`#A3A09A`).
  - Setup not valid: **Save current setup** is disabled; the footer says "Fix the setup to save it."
  - Saving: a name form opens with a suggested name (mode plus summary), a clear button and the hint "Up to 30 characters." **Save** stays disabled while the name has a problem. Problems show in orange in the footer: "Enter a name.", "Use 30 characters or fewer.", "A preset with this name already exists." Names are trimmed and must be unique without regard to case.
  - Saved list: each row shows the name (Barlow SemiBold 18) and the mode and summary (Barlow 15, grey). Tap the row to load the preset into setup. Tap the orange **Start** capsule to close the sheet and start at once. The **…** menu holds **Rename** and **Delete**.
  - Renaming: the same name form, titled **Rename Preset**, prefilled with the current name.
  - Deleting: swipe the row (Delete in red, Rename in blue) or use the **…** menu. Delete acts at once.
  - Loading a preset of another mode: the app stores that setup for its mode and switches the mode picker to it.
  - During a workout: presets are not reachable. The sheet opens only from setup, so a preset cannot change while a workout runs or is paused.
  - Damaged stored entry: the app drops only that entry and keeps the others. No message.
- **Copy (shipped, in the String Catalog).**

  | English | de | es | fr | it | ja | ko | pt-BR | ru | zh-Hans | zh-Hant |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Presets | Vorlagen | Preajustes | Préréglages | Preset | プリセット | 프리셋 | Predefinições | Шаблоны | 预设 | 預設組 |
  | Save current setup | Aktuelle Einstellungen sichern | Guardar configuración actual | Enregistrer les réglages actuels | Salva impostazioni attuali | 現在の設定を保存 | 현재 설정 저장 | Salvar ajustes atuais | Сохранить текущие настройки | 存储当前设置 | 儲存目前設定 |
  | No presets yet. | Noch keine Vorlagen. | Aún no hay preajustes. | Aucun préréglage pour l’instant. | Ancora nessun preset. | プリセットはまだありません。 | 아직 프리셋이 없습니다. | Nenhuma predefinição ainda. | Шаблонов пока нет. | 暂无预设。 | 尚無預設組。 |
  | Start | Start | Empezar | Démarrer | Avvia | スタート | 시작 | Iniciar | Старт | 开始 | 開始 |
  | Rename | Umbenennen | Renombrar | Renommer | Rinomina | 名前を変更 | 이름 변경 | Renomear | Переименовать | 重命名 | 重新命名 |
  | Delete | Löschen | Eliminar | Supprimer | Elimina | 削除 | 삭제 | Apagar | Удалить | 删除 | 刪除 |

  New preset text must reuse these terms. Every new string goes through `FitnessTimer/Resources/Localizable.xcstrings` with a reviewed translation in all 11 languages.
- **Accessibility.**
  - Every control is at least 44 × 44 points.
  - A row reads as one element with the hint "Loads this preset into the setup." Start reads "Start <name>"; the menu reads "More for <name>".
  - Swipe actions have text labels, and the same actions are in the visible **…** menu, so VoiceOver and Switch Control users never depend on a swipe.
  - With long names, long translations or large text, the Start and menu buttons move under the name instead of shrinking the label.
  - Mode and phase are always written in text, never shown by colour alone.
- **iPhone, iPad and Apple Watch.** iPhone and iPad share one design; the sheet uses the system sheet size on iPad. Apple Watch has no presets. A watch preset list is part of [preset sync](preset-sync.md) and needs its own design (a short list of names with a Start action, following the watchOS guidance to limit rows).
- **What not to do.**
  - Do not open presets during a workout.
  - Do not add folders, tags, reordering or sharing until people ask; a short sorted list is the product.
  - Do not let the list imply sync between devices.
  - If presets ever sync, add a confirmation before delete. HIG (iCloud): "Warn about the consequences of deleting a document."
  - Do not colour the Start capsule by phase; orange means "go" on every screen.
- **Human Interface Guidelines.** [Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables): "Keep item text succinct so row content is comfortable to read."

## Background

### What this feature enables

- **Three-format athlete.** Dee trains EMOM 12 × 1:00 on Monday, Tabata 20/10 × 8 on Wednesday and heavy Rest 2:30 on Friday. She saves three presets once. Each day she opens Presets and taps **Start** on the one she needs.
- **Coach.** Eli runs three classes a day from the gym iPad. He keeps "Warm-up EMOM 10", "WOD AMRAP 15" and "Finisher Tabata". Between classes he loads the next one, checks it on the setup screen, and starts it when the class is ready.
- **Rehab block.** Fay follows a physio plan with Intervals 0:40 / 1:20 × 6. She saves it as "Knee rehab" so she does not mix it up with her normal Intervals setup.

**How the Apple technology works.** No special system API is needed. Presets are app data. FIT TMR encodes the list as JSON with `Codable` and stores it in `UserDefaults` through the same store as the other [stored settings](stored-settings.md). The earlier plan proposed SwiftData, Apple's object database (`@Model` classes, a `ModelContainer` and a `ModelContext`). SwiftData adds schema versions and can share a store with a widget through an App Group. Both options keep data on the device only; nothing syncs unless the app adds CloudKit or WatchConnectivity.

### How other apps do it

- **SmartWOD Timer (SmartWOD GmbH).** The App Store listing says "Save any setup as a preset and start with one tap." What works: the same one-tap start as FIT TMR. Note: one user review says some saved workouts were lost. Lesson: stored data must survive updates; FIT TMR drops only a damaged entry and keeps the rest.
- **Interval Timer Plus (Su-Au Hwang).** The listing says "Prepare and save your settings in presets" and "Pick your presets and start with just 1-tap." Version 2.2.7 notes say "All your presets sync between your Apple Watch and iPhone," and version 2.2 added preset sharing. A 2.2.9 fix: the main screen did not show preset edits until restart. What to copy: one-tap start. What to avoid now: sharing and sync, which add scope and change our product promises.
- **Interval Timer ++ (Sunny Studio).** The listing offers "Multiple timers for quick access"; timers can be named, reordered by drag and deleted by swipe; unlimited timers need the Pro upgrade. What works: swipe to delete is familiar. What to avoid: a paywall on the number of presets, and reorder before people need it.
- **Seconds Pro Interval Timer (Runloop).** The listing says you can "Start from a HIIT, Tabata or circuit template" and "every timer you make can be run as many times as you like." Version 26.0 rebuilt the templates and timer editors. What works: templates for common formats. What to avoid for FIT TMR: compound and chained timers; FIT TMR stays with four simple modes.

**Lessons for FIT TMR**

- One-tap Start from the list is the core value. Keep it.
- A short list sorted by name is enough. Reorder, folders and sharing are later ideas.
- Validate every stored preset and drop only a damaged one.
- Do not charge for, or limit, the number of presets.

### Why we would do it

- People repeat the same workouts. One tap loads or starts a saved one.
- Coaches reuse class formats on a shared iPad.
- Presets are the content that [widgets](widgets.md), [controls](controls.md), [App Intents](app-intents-siri.md) and [preset sync](preset-sync.md) need.

### Why we might not

- Presets changed the README product constraints ("no account, history, or saved presets"). This was a product decision, now made.
- SwiftData would add schema versioning work for every later model change. The built design avoided it.
- Every new place that shows presets (watch, widget, control) adds design and test work.

### How it fits FIT TMR today

- `FitnessTimer/Domain/WorkoutPreset.swift`: `WorkoutPreset` (id, name, configuration), `WorkoutPresets` (sorted, unique names, lossy decoding) and `PresetNameError`. `WorkoutPreset.maximumNameLength` is 30.
- `FitnessTimer/Persistence/WorkoutLibrary.swift`: `savePreset`, `renamePreset` and `deletePreset`, written through `WorkoutStore`.
- `FitnessTimer/Features/PresetsView.swift`: the sheet, the name form and the row. `FitnessTimer/Features/WorkoutSetupView.swift`: the bookmark button and the load logic.
- `FitnessTimer/Features/TimerPreviews.swift` has a "Presets" preview.
- Tests: `FitnessTimerTests/WorkoutPresetTests.swift`, `FitnessTimerTests/WorkoutStoreTests.swift` and `FitnessTimerUITests/PresetTests.swift` (save, load, start, rename and delete; accessibility text sizes; landscape).
- Apple Watch compiles the same domain and store code but shows no preset screen.

## Technical plan

### What was built

Built on branch `feature/persistence-presets` and merged into `main` on 2026-10-31 (archived plan: `plans/archive/persistence-presets/`). Differences from the earlier plan:

- Presets are a Codable array in the same store (`WorkoutPresets`), not a SwiftData model and not a separate `PresetStore`. Decoding drops a damaged or duplicate entry and keeps the others.
- Tests are in `FitnessTimerTests/WorkoutPresetTests.swift`, not the planned `PresetStoreTests.swift`.
- Swipe actions are mirrored by a visible menu for accessibility.
- After merge, the bookmark button moved so START gets the full width. It now leads a toolbar row above the mode picker, or shares the mode-picker row in short, wide windows.
- Apple Watch has no preset screen and no sync.
- The listing copy, privacy policy, support page and terms of use describe the stored values (`Marketing/AppStore/`).

### Follow-up work

- Shared container: presets move with the other values when the App Group is added (see [stored settings](stored-settings.md)). Widgets, controls and intents read them from there.
- Delete confirmation or undo: add before any sync ships. RED: a `PresetTests` UI test that deletes and then expects a confirmation or an undo control. GREEN: add it to `PresetsView`.
- Watch preset list: only with [preset sync](preset-sync.md).

### Verification

- Done: `Scripts/verify.sh` exit 0 on 2026-10-31 (iPhone 17 and Apple Watch SE 3 44mm simulators). The archived context records reviewed screenshots of the sheet in portrait, accessibility XXXL, landscape and the duplicate-name error.
- Manual check: save a preset, relaunch, load it, start it, rename it and delete it.
- Not verified: physical devices; Duo hardware or the Duo simulator. `LayoutTests` and `PoseLayoutTests` cover the setup header in generic rotations only.
- `README.md` still says the bookmark button is "next to START". The code now puts it in the toolbar row above the mode picker. Fix the README in a separate change.

## Research

### Platform availability

- `UserDefaults` and `Codable`: all supported OS versions (minimum iOS, iPadOS and watchOS 26.0).
- SwiftData `ModelConfiguration` (not used): iOS 17+, watchOS 10+. The full initializer takes `groupContainer:` and `cloudKitDatabase:`. With an App Group entitlement and no explicit URL, SwiftData places the store in the group container root.
- iOS 26 SwiftData adds class inheritance and migration guidance (WWDC25 session 291). The preset model does not need inheritance.

### Entitlements, capabilities and Info.plist keys

- None beyond [stored settings](stored-settings.md). CloudKit later needs the iCloud capability and a container identifier.

### App Review and policy notes

- Local storage of presets is not data collection.
- `Marketing/AppStore/privacy-policy.md` says presets stay on the device and are not copied between devices. Any sync must change that text in the same release.

### Open questions

- Should the watch get a preset list? Not planned; it depends on [preset sync](preset-sync.md) and affects [watch complications](watch-complications.md).
- Should delete ask for confirmation now? Not needed while presets stay on one device.

### Sources

Read on 2026-10-31:

- [Lists and tables, Human Interface Guidelines (Apple)](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables)
- [iCloud, Human Interface Guidelines (Apple)](https://developer.apple.com/design/human-interface-guidelines/icloud)
- [SmartWOD Timer, App Store listing](https://apps.apple.com/us/app/smartwod-timer-wod-timer/id1248966041)
- [Interval Timer Plus, App Store listing](https://apps.apple.com/us/app/id1554256831)
- [Interval Timer ++, App Store listing](https://apps.apple.com/us/app/id1327053127)
- [Seconds Pro Interval Timer, App Store listing](https://apps.apple.com/us/app/seconds-pro-interval-timer/id363978811)

Read for the earlier version of this document:

- [ModelConfiguration (Apple)](https://developer.apple.com/documentation/swiftdata/modelconfiguration)
- [WWDC25 291: SwiftData inheritance and schema migration](https://developer.apple.com/videos/play/wwdc2025/291)
- [Apple Developer Forums: adding an App Group to an existing SwiftData app](https://developer.apple.com/forums/thread/789173)
