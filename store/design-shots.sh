#!/bin/bash
# Design exploration captures (branch design/explore only): builds Debug, runs it in its own simulator
# ("DeadBolt design"), seeds the same demo progress as store/screenshots.sh and captures Home and one Step
# for the shipped look (baseline) and for `-design A|B|C`.
# Usage: store/design-shots.sh [baseline A B C ...]   (default: all four)   |   store/design-shots.sh --cleanup
set -euo pipefail
cd "$(dirname "$0")/.."
BUNDLE=com.harrisonfischberg.deadbolt
OUT=${OUT:-/Users/harrison/projects/design-review/deadbolt}
NAME="DeadBolt design"
DEV=$(xcrun simctl list devices | grep "$NAME (" | grep -oE '[0-9A-F-]{36}' | head -1 || true)
if [ "${1:-}" = "--cleanup" ]; then [ -z "$DEV" ] || xcrun simctl delete "$DEV"; exit 0; fi
[ -n "$DEV" ] || DEV=$(xcrun simctl create "$NAME" "iPhone 17 Pro")
xcrun simctl boot "$DEV" 2>/dev/null || true
xcrun simctl bootstatus "$DEV" >/dev/null
xcodebuild -project Deadbolt.xcodeproj -scheme Deadbolt -configuration Debug -destination "id=$DEV" \
  -derivedDataPath build/design/dd -quiet build
xcrun simctl install "$DEV" build/design/dd/Build/Products/Debug-iphonesimulator/Deadbolt.app
xcrun simctl ui "$DEV" appearance "${APPEARANCE:-light}"
xcrun simctl status_bar "$DEV" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3

# Secure level, 11 of 43 handled: Updates finished, a few steps elsewhere, one skipped.
DEMO=$(python3 - <<'PY'
import json
done = ["passcode-set", "passcode-strong", "ios-up-to-date", "auto-updates", "restart-habit",
        "review-devices", "two-factor", "mail-privacy", "ask-to-track", "analytics"]
entries = {i: {"status": "done", "date": 0, "ios": "27.0"} for i in done}
entries["personalized-ads"] = {"status": "skipped", "date": 0, "ios": "27.0"}
print(json.dumps({"onboarded": True, "level": 2, "entries": entries}))
PY
)

shot() {  # shot <file name> [launch arguments]
  local name=$1; shift
  xcrun simctl terminate "$DEV" "$BUNDLE" 2>/dev/null || true
  local dir; dir="$(xcrun simctl get_app_container "$DEV" "$BUNDLE" data)/Library/Application Support"
  mkdir -p "$dir"; printf '%s' "$DEMO" > "$dir/progress.json"
  xcrun simctl launch "$DEV" "$BUNDLE" "$@" >/dev/null
  sleep 5
  xcrun simctl io "$DEV" screenshot "$OUT/$name${SUFFIX:-}.png" 2>/dev/null
}

[ $# -gt 0 ] || set -- baseline A B C
for d in "$@"; do
  if [ "$d" = baseline ]; then args=(); else args=(-design "$d"); fi
  shot "$d-1" ${args[@]+"${args[@]}"}
  shot "$d-2" ${args[@]+"${args[@]}"} -shot step:stolen-device-protection
done
