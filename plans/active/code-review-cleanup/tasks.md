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
- [ ] 14. Stop compiling iPhone-only files into the watch
- [ ] 15. Simplify ActivityClock and add the paused spoken label
- [ ] 16. Delete `unsafeFlags` and `.defaultIsolation(nil)` from Package.swift
- [ ] 17. Delete build settings that do nothing
- [ ] 18. Delete the two Store schemes
- [ ] 19. Remove redundant lint and ignore configuration
- [ ] 20. Delete dead parts of the release and store scripts
- [ ] 21. Delete duplicate UI tests and unused helper parameters

## B. Simplifications

- [ ] 22. Name the lead-in once and put the phase length on the snapshot
- [ ] 23. Use one "Paused or phase" title, one "Done" title and one round line
- [ ] 24. Make TimerReadout own the lead-in digits, the time label and the progress rule
- [ ] 25. Build the "MODE · summary" caption once
- [ ] 26. Move the field text, the spoken value and the ± limit rule into the domain
- [ ] 27. Make DurationWheel bind the draft
- [ ] 28. Use one IconButton
- [ ] 29. Give WorkoutButtonStyle `.filled` and `.outlined` factories
- [ ] 30. Derive PhaseTint and WorkoutStage from the phase
- [ ] 31. Compute the wide layout once and use PhaseTint for the ink
- [ ] 32. Make WorkoutProgress carry a TimerEngine
- [ ] 33. Split the AudioCuePlayer hold API and share one queue helper
- [ ] 34. Share the preview adapters
- [ ] 35. Share one source-checks script
- [ ] 36. Simplify the release scripts
- [ ] 37. Simplify the store scripts
- [ ] 38. Remove duplication from the Python test modules
- [ ] 39. Share one UI-test support folder
- [ ] 40. Use the shared UI-test helpers everywhere
- [ ] 41. Make the UI-test helpers easier to use
- [ ] 42. Use one id for "go again" on both platforms
- [ ] 43. Simplify store_screenshots.sh and move icon rendering into store_assets.py

## C. DI and testing

- [ ] 44. Make AudioCuePlayer handle audio interruptions
- [ ] 45. Parse launch arguments once
- [ ] 46. Inject a base clock into FrozenTimerClock
- [ ] 47. Fix the watch: a completed session shows on the next mode
- [ ] 48. Fix TimerSession tests that cannot fail
- [ ] 49. Move the engine checks out of the readout tests and pin the locale
- [ ] 50. Close the persistence test gaps
- [ ] 51. Extract CompletionLine
- [ ] 52. Extract RoundScheduleEntry
- [ ] 53. Extract RunningLayout
- [ ] 54. Inject WorkoutKeepAlive's dependencies and test it
- [ ] 55. Fix the string scanner
- [ ] 56. Test the verify.sh simulator-name path and fix the simulator error message
- [ ] 57. Check the embedded widget extension in distribution
- [ ] 58. Test tester_notes and the successful upload path
- [ ] 59. Read the App Store Connect credentials once
- [ ] 60. Keep the HTTP status when the error body is not JSON
- [ ] 61. Add guard tests for the generated assets
- [ ] 62. Add a Double Tap device-only test plan (owner decision)

## D. Docs and plans

- [ ] 63. Update the TestFlight notes
- [ ] 64. Fix stale documentation
- [ ] 65. Archive the finished plans (owner check)
