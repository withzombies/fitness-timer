#!/usr/bin/env python3
"""Bound simulator service startup as well as test execution; never report a timeout as success."""

import os
import subprocess
import sys

# A complete platform plan includes the rotation and accessibility matrices; workers run them in parallel.
timeout = int(os.environ.get("XCODE_TEST_TIMEOUT_SECONDS", "1800"))
try:
    result = subprocess.run(sys.argv[1:], check=False, timeout=timeout)
except subprocess.TimeoutExpired:
    print(
        f"Xcode tests did not finish within {timeout}s. Check simulator/test-service connectivity; "
        "the UI test gate has NOT passed.",
        file=sys.stderr,
    )
    raise SystemExit(124) from None
raise SystemExit(result.returncode)
