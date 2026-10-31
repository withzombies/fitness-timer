# Local iPhone16 preflight refusal

The first verification attempt after the shared rotation-wait correction used the existing `Fitness Timer Cloud Phone` simulator (`18A6E9A7-3655-4897-AB4C-F3DF991DFB54`, iOS26.5). `.build/native-migration/rotation-verify.log` shows a simulator application-launch refusal before any rotation-helper assertion runs.

- Portable43 tests pass. Native builds and build-for-testing complete.
- The first native hosted-unit application launch is denied at12:01:33.371 with `FBSOpenApplicationServiceErrorDomain` code1, underlying `FBSOpenApplicationErrorDomain` code6, `Busy` / `Application failed preflight checks`, reported by `SBMainWorkspace`.
- No native45-test success summary is present: the hosted tests could not launch. Subsequent UI tests fail at `app.launch()` with the same refusal.
- At12:02:51, the simulator launch request reports IPC/MIG server died (`-308`), followed by `BUILD INTERRUPTED`.
- A read-only inventory at12:04:53 shows this simulator Shutdown. Its launchd_sim/SpringBoard are no longer present. The freshly cold-booted Duo has live SpringBoardPID37808 and FitnessTimerPID41134 and is running the native pose checks normally.
- No `FitnessTimer*.ips` crash reports were found in the inspected host diagnostic-report directory. The observed preflight denial is not evidence of a product crash.

The available log does not identify the sender of the reported SIGTERM/exit143. Do not attribute it to app code, the new stable-frame wait, or a specific agent without evidence.

The investigation agent performed only read-only log/inventory/process queries, diagnostic exports, one earlier one-second sample of Duo SpringBoard, and attachment-frame extraction. It issued no signals, shutdowns, simulator/Device Hub restarts, process cleanup, UI actions, or runtime mutations.

A targeted cold boot of the intended normal verification simulator, followed by a fresh complete gate, is an environment-recovery experiment the parent coordinates. Do not weaken or skip the hosted unit/UI tests and do not claim this interrupted attempt passed.
