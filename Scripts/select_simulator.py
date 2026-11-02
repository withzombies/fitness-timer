#!/usr/bin/env python3
"""Resolve a simulator name on one platform, preferring its newest available runtime."""

import json
import re
import sys

name = sys.argv[1]
platform = sys.argv[2] if len(sys.argv) > 2 else "iOS"
candidates = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    if f".{platform}-" not in runtime:
        continue
    version = tuple(int(part) for part in re.findall(r"\d+", runtime))
    for device in devices:
        if device["name"] == name and device.get("isAvailable", False):
            candidates.append((version, device["udid"]))
if not candidates:
    prefix = "" if platform == "iOS" else "WATCH_"
    raise SystemExit(f"No available {platform} simulator named {name!r}. "
                     f"Set {prefix}SIMULATOR_NAME or {prefix}SIMULATOR_ID.")
print(max(candidates)[1])
