# Native Duo SpringBoard idle investigation

## Observed behavior

The coordinated run in `.build/native-migration/duo-matrix-bounded.log` reaches pose 5 (Partially Open) without product assertion failures, but XCTest then waits 60 seconds for SpringBoard animation completion before each input. The app's own idle waits and element lookups remain fast, and inputs eventually change the expected values. This is distinct from layout clipping, an unresponsive app, or the Cloud stale-unit-host-PID launch issue.

Comparison with `.build/native-migration/duo-matrix.log`:

- First run reaches pose 5 at elapsed239.14s and pose 6 at299.08s, with zero missing-animation-completion warnings throughout its eight reached poses.
- Bounded run reaches pose 5 at311.70s, then incurs repeated 60-second SpringBoard animation timeouts. At the time of investigation it had six such warnings and was still adjusting Intervals fields.
- Both use the same production source, simulator and assertions. Only the native pose/orientation history and test invocation differ.

## Read-only diagnostics

Target simulator: `B60367A3-675F-4F86-95A5-82FBC2E4349B`, native Duo iOS27.2 runtime. SpringBoard PID37375, app PID23154, runner PID23105. No process, simulator or Device Hub restart was performed by this investigation.

Purpose-built `simctl spawn ... log show` reads are saved under `.build/cloud-distribution/launch-research/duo-springboard-{recent,transition,events}.log`. A one-second read-only SpringBoard sample is `duo-springboard-sample.txt` in that folder.

- Before the bad transition, SpringBoard immediately answers XCTest's animation-idle requests; the last recorded immediate response is11:47:50.734.
- The Closed→Partially Open transition occurs11:48:43–44. SpringBoard records final hinge133.8°, devicePortraitUpsideDown, innerPortrait and `.inner:pri .cover:aux`.
- From11:48:46 onward, SpringBoard receives new animation-idle requests approximately once per minute and does not send completion replies. XCTest times each wait out and proceeds.
- SpringBoard uses approximately0.1% CPU and the app approximately0.2%. In the one-second sample,788/790 main-thread samples wait in Mach receive/run-loop service. This is not evidence of a CPU-bound main-thread hang.
- The logs contain CoverSheet clock animation and many nonmain-window orientation diagnostics. They do not establish a visible Siri/permission alert or other dismissible overlay. Do not dismiss arbitrary system UI based on these log strings.

A potentially misleading message appears at11:48:43.767: `Marking stuck transition as needing autocompletion`, followed by `COMPLETED` at11:48:44.275. The first healthy partial transition at11:37:40 also emits the same message and completes normally. Therefore this message alone does not identify the cause. The healthy transition started in landscapeRight, while the slow one starts physically upside down. An orientation/display-transition-specific idle-notification problem is a hypothesis, not a confirmed root cause.

## Minimal diagnostic recovery options

Coordinate these with the parent controlling Device Hub; do not change the confirmed pose midway through test assertions or restart a live simulator unannounced.

1. At a clean invocation boundary, select the native Closed preset, set a landscape physical orientation, then select Partially Open and allow its native transition to settle before releasing the existing Intervals gate. Compare whether the very next SpringBoard idle request receives a completion response. This changes simulator state only; it does not bypass waits or alter assertions.
2. If retaining all12 poses in one process is unreliable, run the same existing manual test with four poses per invocation, once per native preset, keeping normal XCTest idle behavior and all mode/control assertions. This is an execution partition, not a skipped test. Each invocation must pass; interrupted earlier runs do not constitute successful evidence.
3. A fresh UI runner after the preset is already settled is another diagnostic hypothesis. It may clear stale client-side animation observation, but this has not been tested here. Do not claim it fixes the runtime.

No supported public `simctl` operation was identified that resets SpringBoard's XCTest animation bookkeeping in place. Disabling quiescence, injecting private animation-state notifications, globally disabling animations, arbitrary sleeps in product code, or weakening/skipping assertions would mask the problem and are not recommended.

No product source, test source, test plan or runtime state was mutated by this investigation. Native Device Hub actions remain the parent's responsibility.
