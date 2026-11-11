#!/bin/bash
# Store screenshots: builds Debug, runs it in a simulator made for this run, seeds demo progress,
# captures five screens and adds the captions from store/frame.py.
# Output: store/ios/screenshots/en-US/*.png at 1320x2868 (iPhone 6.9"). DeadBolt is iPhone only, so no iPad set.
# Needs Xcode with the iPhone 17 Pro Max simulator, and python3 with Pillow.
set -euo pipefail
cd "$(dirname "$0")/.."
BUNDLE=com.harrisonfischberg.deadbolt
RAW=build/shots/raw
mkdir -p "$RAW"

DEV=$(xcrun simctl create "Deadbolt screenshots" "iPhone 17 Pro Max")
trap 'xcrun simctl delete "$DEV"' EXIT
xcrun simctl boot "$DEV"
xcrun simctl bootstatus "$DEV" >/dev/null
xcodebuild -project Deadbolt.xcodeproj -scheme Deadbolt -configuration Debug -destination "id=$DEV" \
  -derivedDataPath build/shots/dd -quiet build
xcrun simctl install "$DEV" build/shots/dd/Build/Products/Debug-iphonesimulator/Deadbolt.app
xcrun simctl ui "$DEV" appearance light
xcrun simctl status_bar "$DEV" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3

# Demo progress on the Secure level: Updates finished, a few steps elsewhere.
DEMO=$(python3 - <<'PY'
import json
done = ["passcode-set", "passcode-strong", "ios-up-to-date", "auto-updates", "restart-habit",
        "review-devices", "two-factor", "mail-privacy", "ask-to-track", "analytics"]
entries = {i: {"status": "done", "date": 0, "ios": "27.0"} for i in done}
entries["personalized-ads"] = {"status": "skipped", "date": 0, "ios": "27.0"}
print(json.dumps({"onboarded": True, "level": 2, "entries": entries}))
PY
)

# shot <name> <progress.json contents, empty for a first launch> [launch arguments]
shot() {
  local name=$1 seed=$2; shift 2
  xcrun simctl terminate "$DEV" "$BUNDLE" 2>/dev/null || true
  local dir; dir="$(xcrun simctl get_app_container "$DEV" "$BUNDLE" data)/Library/Application Support"
  mkdir -p "$dir"; rm -f "$dir/progress.json"
  [ -z "$seed" ] || printf '%s' "$seed" > "$dir/progress.json"
  xcrun simctl launch "$DEV" "$BUNDLE" "$@" >/dev/null
  sleep 5
  xcrun simctl io "$DEV" screenshot "$RAW/$name.png" 2>/dev/null
}

shot 01-level '{"onboarded":true,"entries":{}}'
shot 02-step "$DEMO" -shot step:stolen-device-protection
shot 03-home "$DEMO"
shot 04-guide "$DEMO" -shot guide:border
shot 05-private ''

python3 store/frame.py "$RAW" store/ios/screenshots/en-US
