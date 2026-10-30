#!/bin/bash
set -euo pipefail

# Xcode Cloud runs this from ci_scripts before resolving the generated project.
cd "${CI_PRIMARY_REPOSITORY_PATH:?Xcode Cloud must provide the repository path}"
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_INSTALL_CLEANUP=1

for tool in xcodegen swiftformat swiftlint; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        brew install "$tool"
    fi
done

xcodegen --version
swiftformat --version
swiftlint version
xcodegen generate
swiftformat --lint .
swiftlint lint --strict
python3 -m unittest discover -s Scripts/tests
swift test -Xswiftc -warnings-as-errors
