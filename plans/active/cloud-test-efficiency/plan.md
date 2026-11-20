# Cloud test efficiency and build 126 failures

## Goal

Reduce repeated Cloud execution while retaining meaningful iPhone, iPad and Watch coverage, identify every reported failure, and fix reproducible problems without skipping or weakening tests. Preserve the full local verification suite.

## Acceptance

- Retain required native tests on one explicit iPhone, one explicit iPad and one explicit Watch for routine workflows; replace expanding recommended-device groups.
- Keep full test functions/plans intact. Reduce redundant device repetitions and redundant build actions, not failed coverage.
- Record all Cloud build 126 failures with test/device, observed error and root-cause confidence; distinguish app bugs, test timing flaws and simulator infrastructure failures.
- Reproduce/fix layout and timing issues with RED/GREEN evidence, then full local verification including iPad affected checks.
- Read back saved workflow settings and report limits: source changes only affect future builds, local success does not prove Cloud success.
- Preserve pre-existing edits to both xcstrings catalogs and unrelated untracked review/TestFlight files. Configure automatic external delivery as explicitly requested; no immediate existing-build distribution or App Review submission.

## November 20 steering

The user no longer wants standalone Internal TestFlight builds: disable both phone/watch Internal workflows, make External TestFlight automatic for every branch push and tag, and make Default workflows manual-only to remove repeated automatic verification. Preserve the external workflow's native required tests, existing tester post-actions, and the existing explicit release-tag App Store workflow.

## Later steering: drastic Cloud reduction

User explicitly requests drastically fewer Cloud tests. Automatic delivery should use dedicated Cloud schemes/plans with20selected smoke tests total:14ononeiPhone,6ononeWatch. Remove automatic iPad testing and exhaustive UI matrices. Preserve normal full schemes/plans and complete local verification; manual Default workflows retain full diagnostics. New Cloud plans limit each test to120seconds. Live settings must be saved/read back; files alone do not change Cloud.
