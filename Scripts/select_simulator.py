#!/usr/bin/env python3
"""Resolve a simulator name to one available device, preferring the newest iOS runtime."""

import json
import re
import sys

name = sys.argv[1]
candidates = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    if ".iOS-" not in runtime:
        continue
    version = tuple(int(part) for part in re.findall(r"\d+", runtime))
    for device in devices:
        if device["name"] == name and device.get("isAvailable", False):
            candidates.append((version, device["udid"]))
if not candidates:
    raise SystemExit(f"No available simulator named {name!r}. Set SIMULATOR_NAME or SIMULATOR_ID.")
print(max(candidates)[1])
