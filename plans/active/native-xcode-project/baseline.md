# Baseline before native migration

Xcode 27.2 (27B48), Swift 6.4.2. Six target IDs and four scheme names are preserved.

## Target membership

### FitnessTimerTests (`A730B3BBCD57D8557D5A33F0`)
- PBXSourcesBuildPhase: FitnessTimerTests/AudioCuePlayerTests.swift, FitnessTimerTests/FrozenTimerClockTests.swift, FitnessTimerTests/SoundAssetTests.swift, FitnessTimerTests/TimerEngineTests.swift, FitnessTimerTests/TimerReadoutTests.swift, FitnessTimerTests/TimerSessionTests.swift, FitnessTimerTests/WorkoutConfigurationTests.swift, FitnessTimerTests/WorkoutPresentationTests.swift

### FitnessTimerWatchTests (`61B4BE791A11C73754611D2C`)
- PBXSourcesBuildPhase: FitnessTimerTests/AudioCuePlayerTests.swift, FitnessTimerTests/FrozenTimerClockTests.swift, FitnessTimerTests/SoundAssetTests.swift, FitnessTimerTests/TimerEngineTests.swift, FitnessTimerTests/TimerReadoutTests.swift, FitnessTimerTests/TimerSessionTests.swift, FitnessTimerTests/WorkoutConfigurationTests.swift, FitnessTimerTests/WorkoutPresentationTests.swift

### FitnessTimerWatch (`311F8D5F4F8D442CFB919E21`)
- PBXSourcesBuildPhase: FitnessTimer/Services/AudioCuePlayer.swift, FitnessTimerWatch/FitnessTimerWatchApp.swift, FitnessTimer/Domain/SoundAsset.swift, FitnessTimer/Timing/TimerDependencies.swift, FitnessTimer/Timing/TimerEngine.swift, FitnessTimer/Domain/TimerReadout.swift, FitnessTimer/Timing/TimerSession.swift, FitnessTimer/Features/TimerTheme.swift, FitnessTimerWatch/WatchControlsView.swift, FitnessTimerWatch/WatchFieldEditor.swift, FitnessTimerWatch/WatchPlatformServices.swift, FitnessTimerWatch/WatchPreviews.swift, FitnessTimerWatch/WatchRunningView.swift, FitnessTimerWatch/WatchTimerRootView.swift, FitnessTimer/Domain/WorkoutConfiguration.swift, FitnessTimer/Domain/WorkoutDraft.swift
- PBXResourcesBuildPhase: FitnessTimerWatch/Assets.xcassets, FitnessTimer/Resources/Fonts/Barlow-Regular.ttf, FitnessTimer/Resources/Fonts/Barlow-SemiBold.ttf, FitnessTimer/Resources/Fonts/BarlowCondensed-Bold.ttf, FitnessTimer/Resources/Fonts/BarlowCondensed-SemiBold.ttf, FitnessTimer/Resources/Fonts/OFL-Barlow.txt, FitnessTimer/Resources/Fonts/OFL-BarlowCondensed.txt, FitnessTimer/Resources/Sounds/beep.wav, FitnessTimer/Resources/Sounds/completion.wav, FitnessTimer/Resources/Sounds/transition.wav

### FitnessTimer (`3E05A8D95959BBAD716E5C91`)
- PBXSourcesBuildPhase: FitnessTimer/Services/AudioCuePlayer.swift, FitnessTimer/App/FitnessTimerApp.swift, FitnessTimer/Features/FoldedSessionSummary.swift, FitnessTimer/Features/RoundSchedule.swift, FitnessTimer/Features/RunningWorkoutView.swift, FitnessTimer/Services/ScreenAwakeController.swift, FitnessTimer/Domain/SoundAsset.swift, FitnessTimer/Timing/TimerDependencies.swift, FitnessTimer/Features/TimerDisplay.swift, FitnessTimer/Timing/TimerEngine.swift, FitnessTimer/Features/TimerPreviews.swift, FitnessTimer/Domain/TimerReadout.swift, FitnessTimer/Features/TimerRootView.swift, FitnessTimer/Timing/TimerSession.swift, FitnessTimer/Features/TimerTheme.swift, FitnessTimer/Domain/WorkoutConfiguration.swift, FitnessTimer/Domain/WorkoutDraft.swift, FitnessTimer/Features/WorkoutSetupView.swift, FitnessTimer/Features/WorkoutView.swift
- PBXResourcesBuildPhase: FitnessTimer/Assets.xcassets, FitnessTimer/Resources/Fonts/Barlow-Regular.ttf, FitnessTimer/Resources/Fonts/Barlow-SemiBold.ttf, FitnessTimer/Resources/Fonts/BarlowCondensed-Bold.ttf, FitnessTimer/Resources/Fonts/BarlowCondensed-SemiBold.ttf, FitnessTimer/Resources/Fonts/OFL-Barlow.txt, FitnessTimer/Resources/Fonts/OFL-BarlowCondensed.txt, FitnessTimer/Resources/Sounds/beep.wav, FitnessTimer/Resources/Sounds/completion.wav, FitnessTimer/Resources/Sounds/transition.wav
- PBXCopyFilesBuildPhase: FitnessTimerWatch.app

### FitnessTimerUITests (`2D7A1FB68E149C2FCCAA6834`)
- PBXSourcesBuildPhase: FitnessTimerUITests/LaunchTests.swift, FitnessTimerUITests/LayoutAssertions.swift, FitnessTimerUITests/LayoutTests.swift, FitnessTimerUITests/PoseLayoutTests.swift, FitnessTimerUITests/StoreScreenshotTests.swift

### FitnessTimerWatchUITests (`CC35EB7193ACC32CFDE6669C`)
- PBXSourcesBuildPhase: FitnessTimerWatchUITests/WatchStoreScreenshotTests.swift, FitnessTimerWatchUITests/WatchWorkoutTests.swift, FitnessTimerWatchUITests/XCTestCase+Capture.swift

## Settings and metadata

Swift 6.0; complete checking; Swift/C warnings as errors; automatic signing ZHKQWG3G6W; iOS/watchOS 26.0. All identifiers stay under dev.aquilon.fitnesstimer. Marketing/build settings 1.0.0/1; old plist inputs contained literal 1.0/1 (corrected to setting substitution). Phone scene manifest, launch color, orientations, four fonts, both font licenses, three WAVs and independent watch companion are retained.

## Discovered tests

Building for debugging...
[Planning deferred tasks]
[1 / 5]
[2 / 6] FitnessTimer
[3 / 7] FitnessTimer
[14 / 19] FitnessTimer
[18 / 21] FitnessTimerTests-product
[19 / 33]
[30 / 33] FitnessTimerTests-product
[32 / 33] FitnessTimerTests-product
Build complete! (2.33 sec)
FitnessTimerTests.FrozenTimerClockTests/freezesARunningSessionAtTheDesignedMoment()
FitnessTimerTests.FrozenTimerClockTests/holdsStillAtZeroUntilTheFirstTickThenAtTheTarget()
FitnessTimerTests.FrozenTimerClockTests/parsesTheStoreScreenshotLaunchArgument()
FitnessTimerTests.SoundAssetTests/bundledSoundsAreValidPCM(asset:)
FitnessTimerTests.TimerEngineTests/countdownAndTransitionsEmitOnce()
FitnessTimerTests.TimerEngineTests/delayedUpdatesSkipObsoleteCuesAndFindCurrentPhase()
FitnessTimerTests.TimerEngineTests/emomTransitionsOnScheduleWithoutExtraPreparation()
FitnessTimerTests.TimerEngineTests/negativeElapsedTimeIsClamped()
FitnessTimerTests.TimerEngineTests/preparationIsSeparateFromWorkoutTime()
FitnessTimerTests.TimerEngineTests/restModeStartsWithUnlimitedWork()
FitnessTimerTests.TimerEngineTests/shortIntervalsOnlyCountAvailableSeconds()
FitnessTimerTests.TimerEngineTests/singleCountdownFinishesAtZero(mode:)
FitnessTimerTests.TimerEngineTests/workRestHasCorrectRoundsAndNoFinalRest()
FitnessTimerTests.TimerReadoutTests/emomShowsAndBeepsEachSecondBeforeNextRound(seconds:)
FitnessTimerTests.TimerReadoutTests/lastIntervalAnnouncesCompletionInsteadOfAnotherRound()
FitnessTimerTests.TimerReadoutTests/pausedWarningDoesNotAnnounceANewInterval()
FitnessTimerTests.TimerReadoutTests/restWorkCountsUpAndRecoveryAnnouncesWork()
FitnessTimerTests.TimerReadoutTests/workAndRestBothHaveAudibleLeadIns(boundary:)
FitnessTimerTests.TimerSessionTests/amrapRoundsAreManualAndCannotBecomeNegative()
FitnessTimerTests.TimerSessionTests/audioFailurePreservesVisualTiming()
FitnessTimerTests.TimerSessionTests/backgroundReconcilesWithoutReplayingMissedCues()
FitnessTimerTests.TimerSessionTests/foregroundCompletionStopsKeepingScreenAwake()
FitnessTimerTests.TimerSessionTests/mutingStopsAudioAndDoesNotReplayOnUnmute()
FitnessTimerTests.TimerSessionTests/pauseFreezesTimeAndResumeDoesNotAddPreparation()
FitnessTimerTests.TimerSessionTests/repeatedCommandsDoNotRestartOrReplayCues()
FitnessTimerTests.TimerSessionTests/resetCancelsOldSessionBeforeRestart()
FitnessTimerTests.TimerSessionTests/restCuesPauseAndInvalidActions()
FitnessTimerTests.TimerSessionTests/restRepeatsManualWorkAndTimedRecovery()
FitnessTimerTests.TimerSessionTests/startsPreparationAndKeepsForegroundScreenAwake()
FitnessTimerTests.TimerSessionTests/workoutCompletedInBackgroundReturnsSilently()
FitnessTimerTests.WorkoutConfigurationTests/defaultsMatchWorkoutFormats()
FitnessTimerTests.WorkoutConfigurationTests/intervalsOmitFinalRest()
FitnessTimerTests.WorkoutConfigurationTests/rejectsInvalidAndOverflowingConfigurations()
FitnessTimerTests.WorkoutPresentationTests/clockTextHandlesSecondsMinutesAndHours()
FitnessTimerTests.WorkoutPresentationTests/editableDraftStartsWithModeDefaults(mode:)
FitnessTimerTests.WorkoutPresentationTests/editorEnforcesStepperBounds()
FitnessTimerTests.WorkoutPresentationTests/everyEditableFieldUsesItsStepAndClamps(mode:)
FitnessTimerTests.WorkoutPresentationTests/invalidDraftExplainsWhyItCannotStart()
FitnessTimerTests.WorkoutPresentationTests/invalidTextCannotReusePreviousDuration(text:)
FitnessTimerTests.WorkoutPresentationTests/savedConfigurationsSummarizeTheirActualValues()
FitnessTimerTests.WorkoutPresentationTests/stepperUsesModeSpecificStepsAndBounds()
FitnessTimerTests.WorkoutPresentationTests/summariesAndCompactClockMatchDesign()
