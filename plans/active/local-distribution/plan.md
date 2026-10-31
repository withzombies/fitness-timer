# Local build and distribution

Implement the approved local fallback with `Scripts/distribute.py`: build verifies a clean committed revision and exports a signed eligible IPA; upload sends that exact artifact to Internal Testers; external and app-store explicitly promote that same verified build. Preserve Cloud/tag behavior and use Xcode27.2, Aquilon signing and the embedded watch companion. Keep artifacts, secrets and operational responses outside tracked state.

Acceptance: RED–GREEN policy/regression tests; full existing verification; signed archive and IPA inspected; real local upload processed, eligible and assigned to Internal Testers. External/App Review commands are implemented and tested without submitting the current app for either review. Record the required Cloud build-counter handoff. No skipped tests, new framework, Fastlane, billing change, release tag or deployment increase.
