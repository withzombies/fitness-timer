#!/bin/bash
set -euo pipefail

# Xcode Cloud runs this from ci_scripts before building the committed native project.
cd "${CI_PRIMARY_REPOSITORY_PATH:?Xcode Cloud must provide the repository path}"
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_INSTALL_CLEANUP=1

for tool in swiftformat swiftlint; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        brew install "$tool"
    fi
done

swiftformat --version
swiftlint version
Scripts/check_sources.sh
python3 Scripts/configure_cloud_tests.py
python3 -m Scripts.configure_cloud_version
