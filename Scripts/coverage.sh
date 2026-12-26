#!/bin/sh
# Prints a Markdown line coverage table. Run after `swift test --enable-code-coverage`.
# ITLibraryEngine.swift is left out: it only runs against a real Music library.
set -eu
MINIMUM=80
python3 - "$(swift test --show-codecov-path)" "$MINIMUM" <<'PY'
import json, sys

covered = total = 0
print("## Line coverage\n\n| File | Lines |\n|---|---|")
for file in json.load(open(sys.argv[1]))["data"][0]["files"]:
    name = file["filename"].partition("/Sources/MediaBridgeMac/")[2]
    if not name or name.endswith("ITLibraryEngine.swift"):
        continue
    lines = file["summary"]["lines"]
    covered += lines["covered"]
    total += lines["count"]
    print(f"| {name} | {100 * lines['covered'] / lines['count']:.0f}% |")
percent = 100 * covered / total
print(f"| **Total** | **{percent:.0f}%** |\n")
print("`ITLibraryEngine.swift` is not counted: it needs a real Music library.")
sys.exit(0 if percent >= float(sys.argv[2]) else 1)
PY
