# Tasks: code review cleanup

Each item is one commit. Details and verification are in plan.md.


## A. Deletions

- [x] 1. Delete redundant unit tests
- [x] 2. Replace the duplicate test doubles in the clock tests
- [x] 3. Move the test-only `cue(from: Duration?, to:)` overload into the test target
- [x] 4. Remove dead state from TimerSession
- [x] 5. Reduce `ShownActivity.phase` to the phase index and the pause flag
- [x] 6. Remove dead mode branches and the `seconds(_:)` helper from TimerEngine
- [x] 7. Remove small unused API in the domain and persistence code
- [x] 8. Delete the unused `PrimaryAction` cases
- [x] 9. Remove `throws` from `CuePlaying.play`
- [x] 10. Delete the second Health authorization request from WorkoutKeepAlive
- [x] 11. Make `WorkoutDraft.configuration` non-throwing and delete the dead fallbacks
- [x] 12. Validate field ranges in the throwing init and delete the overflow code
- [x] 13. Remove unused view plumbing
- [x] 14. Stop compiling iPhone-only files into the watch
- [x] 15. Simplify ActivityClock and add the paused spoken label
- [x] 16. Delete `unsafeFlags` and `.defaultIsolation(nil)` from Package.swift
- [x] 17. Delete build settings that do nothing
- [x] 18. Delete the two Store schemes
- [x] 19. Remove redundant lint and ignore configuration
- [x] 20. Delete dead parts of the release and store scripts
- [x] 21. Delete duplicate UI tests and unused helper parameters

## B. Simplifications

- [x] 22. Name the lead-in once and put the phase length on the snapshot
- [x] 23. Use one "Paused or phase" title, one "Done" title and one round line
- [x] 24. Make TimerReadout own the lead-in digits, the time label and the progress rule
- [x] 25. Build the "MODE · summary" caption once
- [x] 26. Move the field text, the spoken value and the ± limit rule into the domain
- [x] 27. Make DurationWheel bind the draft
- [x] 28. Use one IconButton
- [x] 29. Give WorkoutButtonStyle `.filled` and `.outlined` factories
- [x] 30. Derive PhaseTint and WorkoutStage from the phase
- [x] 31. Compute the wide layout once and use PhaseTint for the ink
- [x] 32. Make WorkoutProgress carry a TimerEngine
- [x] 33. Split the AudioCuePlayer hold API and share one queue helper
- [x] 34. Share the preview adapters
- [x] 35. Share one source-checks script
- [x] 36. Simplify the release scripts
- [x] 37. Simplify the store scripts
- [x] 38. Remove duplication from the Python test modules
- [x] 39. Share one UI-test support folder
- [x] 40. Use the shared UI-test helpers everywhere
- [x] 41. Make the UI-test helpers easier to use
- [x] 42. Use one id for "go again" on both platforms
- [x] 43. Simplify store_screenshots.sh and move icon rendering into store_assets.py

## C. DI and testing

- [x] 44. Make AudioCuePlayer handle audio interruptions
- [x] 45. Parse launch arguments once
- [x] 46. Inject a base clock into FrozenTimerClock
- [x] 47. Fix the watch: a completed session shows on the next mode
- [x] 48. Fix TimerSession tests that cannot fail
- [x] 49. Move the engine checks out of the readout tests and pin the locale
- [x] 50. Close the persistence test gaps
- [x] 51. Extract CompletionLine
- [x] 52. Extract RoundScheduleEntry
- [x] 53. Extract RunningLayout
- [x] 54. Inject WorkoutKeepAlive's dependencies and test it
- [x] 55. Fix the string scanner
- [x] 56. Test the verify.sh simulator-name path and fix the simulator error message
- [x] 57. Check the embedded widget extension in distribution
- [x] 58. Test tester_notes and the successful upload path
- [x] 59. Read the App Store Connect credentials once
- [x] 60. Keep the HTTP status when the error body is not JSON
- [x] 61. Add guard tests for the generated assets
- [ ] 62. Add a Double Tap device-only test plan (owner decision)

## D. Docs and plans

- [x] 63. Update the TestFlight notes
- [x] 64. Fix stale documentation
- [x] 65. Archive the finished plans (owner check)
  - [ ] Owner (plan step 6): the untracked `plans/active/background-live-activity-review/` disappeared during item 65. Git never tracked it, so git cannot restore it. Decide whether to recover it from a backup and archive it with a "Superseded by 86157a7" line, or let it go.
