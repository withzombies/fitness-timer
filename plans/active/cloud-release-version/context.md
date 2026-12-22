# Context

The push of `92bc852` triggered External TestFlight build 131 from the closed 1.0.0 train. The public Apple lookup for app 6828951924 returned FIT TMR 1.0.0. Xcode Cloud already runs External TestFlight on each branch push and tag, and App Store Release on `release-*` tags.

Before coding, reviewed these public implementations and guides in full for their relevant behavior:

- [Fastlane app_store_build_number](https://docs.fastlane.tools/actions/app_store_build_number/) separates the live version from a TestFlight/edit version and reports the retrieved version alongside its build number.
- [Apple agvtool QA1827](https://developer.apple.com/library/archive/qa/qa1827/_index.html) describes stamping one explicit marketing version across targets while treating build numbers separately. The project already centralizes both settings, so apply the version to the shared xcconfig.
- [Semantic Release FAQ](https://semantic-release.org/support/faq/) covers reading the published-version registry, stamping the artifact during preparation, and avoiding a version commit in the release process.
- [Apple lookup guide](https://developer.apple.com/library/archive/documentation/AudioVideo/Conceptual/iTuneSearchAPI/LookupExamples.html), [Xcode Cloud environment variables](https://developer.apple.com/documentation/xcode/environment-variable-reference), and [custom build scripts](https://developer.apple.com/documentation/xcode/writing-custom-build-scripts.md) document the lookup and archive hook integration.

The user approved focused local Python tests and requested that Xcode builds and simulator tests stay in Xcode Cloud. The focused suite failed before the version helper existed. After implementation, all 14 tests in the Cloud versioning and test-plan modules passed. A live invocation returned 1.0.0 and selected 2.0.0.
