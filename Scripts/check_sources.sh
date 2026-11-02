#!/bin/bash
set -euo pipefail
# The source gates shared by Scripts/verify.sh and the Xcode Cloud post-clone hook. Stops on the first failure.
cd "$(dirname "$0")/.."
swiftformat --lint . --config .swiftformat --unexclude .
swiftlint lint --strict
python3 -m unittest discover -s Scripts/tests
swift test -Xswiftc -warnings-as-errors
