# Simulator console lines

Status: complete on 2026-10-31. Merged into `main`. The watch UI tests were left to Xcode Cloud.

Goal: explain each console line from a FIT TMR run on the iOS 27.2 simulator (user log), fix the lines that the app causes without need, and record the result in `docs/troubleshooting/simulator-console.md` so that nobody investigates them again.

Approach:
1. Reproduce on a private iOS 27.2 simulator and the assigned watchOS 27.2 simulator. Show the Xcode-equivalent console with `SIMCTL_CHILD_OS_ACTIVITY_DT_MODE=YES xcrun simctl launch --console-pty`. Drive launch, Presets, start (3-2-1 cues), pause, resume, mute, reset, editor, background and foreground with a temporary, uncommitted XCUITest that attaches to the running app.
2. Compare each line with a blank SwiftUI app (scratch area, not in the repo) on the same runtime. Find the caller with LLDB breakpoints.
3. Fix app-caused lines at the cause with RED-GREEN-REFACTOR. Never hide lines with environment variables or code.
4. Document each line, link the page from README.md, and run `Scripts/verify.sh`.
