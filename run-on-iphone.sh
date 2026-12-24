#!/bin/bash
# Builds Lookabout and installs it on the iPhone plugged into this Mac.
# Usage: ./run-on-iphone.sh [TEAM_ID]
set -uo pipefail
cd "$(dirname "$0")"
command -v xcodebuild >/dev/null || { echo "Xcode is not installed."; exit 1; }
TEAM="${1:-}"
if [ -z "$TEAM" ]; then
  TEAM=$(security find-certificate -a -c "Apple Development" -p 2>/dev/null | openssl x509 -noout -subject 2>/dev/null | sed -nE 's/.*OU ?= ?([A-Z0-9]{10}).*/\1/p' | head -1)
fi
[ -z "$TEAM" ] && { echo "No signing team found. Open Lookabout.xcodeproj, pick your team under Signing & Capabilities, then press Run."; exit 1; }
echo "Signing team: $TEAM"
xcrun devicectl list devices --json-output /tmp/lookabout-devices.json >/dev/null 2>&1
DEVICE=$(python3 - <<'P'
import json
try:
    for d in json.load(open('/tmp/lookabout-devices.json'))['result']['devices']:
        h=d.get('hardwareProperties',{}); c=d.get('connectionProperties',{})
        if h.get('deviceType')=='iPhone' and c.get('pairingState')=='paired' and c.get('tunnelState')!='unavailable':
            print(h['udid']); break
except Exception: pass
P
)
[ -z "$DEVICE" ] && { echo "No iPhone found. Plug it in, unlock it, tap Trust, and turn on Developer Mode."; exit 1; }
echo "Building. The first time takes a few minutes."
if ! xcodebuild -project Lookabout.xcodeproj -scheme Lookabout -configuration Debug -destination "id=$DEVICE" -derivedDataPath build \
  DEVELOPMENT_TEAM="$TEAM" -allowProvisioningUpdates build > build.log 2>&1; then
  grep -E "error:" build.log | sort -u | head -20; echo "Build failed. Full log: build.log"; exit 1
fi
xcrun devicectl device install app --device "$DEVICE" build/Build/Products/Debug-iphoneos/Lookabout.app || exit 1
xcrun devicectl device process launch --device "$DEVICE" studio.hellayella.lookabout || echo "Installed. Open Lookabout on the phone."
