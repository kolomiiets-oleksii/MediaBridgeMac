#!/bin/zsh
# Does the reader work inside a sandboxed, hardened-runtime app? Ad-hoc signed, no developer account.
# Usage: Spikes/Sandbox/check.sh   (from anywhere). Prints the first demo line per variant.
# Leaves ~/Library/Containers/dev.mbmac.sbx.* behind (32 KB each; macOS protects them from rm).
set -euo pipefail
ROOT=${0:A:h:h:h}
OUT=$(mktemp -d)
cd "$ROOT/Example" && swift build -c release >/dev/null
BIN=$(swift build -c release --show-bin-path)/mbmac-demo

variant() { # name, extra entitlement keys
  local app="$OUT/$1.app/Contents"
  mkdir -p "$app/MacOS" && cp "$BIN" "$app/MacOS/mbmac-demo"
  cat > "$app/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>dev.mbmac.sbx.$1</string><key>CFBundleExecutable</key><string>mbmac-demo</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>
PLIST
  cat > "$OUT/$1.entitlements" <<PLIST
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>com.apple.security.app-sandbox</key><true/>$2</dict></plist>
PLIST
  codesign -s - -f -o runtime --entitlements "$OUT/$1.entitlements" "$OUT/$1.app" 2>/dev/null
  print -n "$1: "
  (cd "$OUT" && "$app/MacOS/mbmac-demo" 2>&1 | head -1)
  if [[ -d ~/Library/Containers/dev.mbmac.sbx.$1 ]]; then print "  sandbox applied: yes (container exists)"; else print "  sandbox applied: NO"; fi
}

variant sandboxOnly ""
variant sandboxMusicReadOnly "<key>com.apple.security.assets.music.read-only</key><true/>"
rm -rf "$OUT"
