# Parallel platform verification

Run independent iOS and watchOS verification concurrently to shorten the local release gate, keeping formatting, strict lint, Python and portable Swift checks first. Each platform must retain Debug and Release builds, build-for-testing, its full native test plan, the bounded test runner and serial UI execution. Use separate simulators, derived data, logs and result bundles. Wait for and report both platform outcomes, failing overall if either fails.

Do not shard or weaken UI tests, change app behavior or distribution, or claim a real parallel native pass without executing it. The current release archive/upload must not be interrupted. Native integration validation follows separately; the serial iOS matrix remains the dominant duration.
