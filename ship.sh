#!/bin/bash
# Gets the newest Lookabout from GitHub, builds it and sends it to TestFlight.
# Internal testers only. Uses the Apple account already signed in to Xcode.
# Usage: ./ship.sh
set -euo pipefail
main() {
  cd "$(dirname "$0")"
  local out log build
  out=$(mktemp -d); log="$out/ship.log"
  trap 'echo; echo "It stopped. Last lines:"; { grep -E "error:|error " "$log" || tail -20 "$log"; } 2>/dev/null | sort -u | head -20; echo "Full log: $log"' ERR

  echo "1/3 Getting the newest version"
  git pull --ff-only origin main >>"$log" 2>&1

  # Date and time, so every build number is higher than the last
  build="$(date +%y%m%d).$((10#$(date +%H%M)))"
  echo "2/3 Building $build. This takes a few minutes."
  xcodebuild archive -project Lookabout.xcodeproj -scheme Lookabout -configuration Release \
    -destination 'generic/platform=iOS' -archivePath "$out/Lookabout.xcarchive" \
    CURRENT_PROJECT_VERSION="$build" -allowProvisioningUpdates >>"$log" 2>&1

  cat >"$out/export.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>method</key><string>app-store-connect</string>
<key>destination</key><string>upload</string>
<key>signingStyle</key><string>automatic</string>
<key>teamID</key><string>T7R4CPCHT9</string>
<key>testFlightInternalTestingOnly</key><true/>
<key>manageAppVersionAndBuildNumber</key><false/>
<key>uploadSymbols</key><true/>
</dict></plist>
P
  echo "3/3 Sending it to TestFlight"
  xcodebuild -exportArchive -archivePath "$out/Lookabout.xcarchive" -exportOptionsPlist "$out/export.plist" \
    -exportPath "$out/export" -allowProvisioningUpdates >>"$log" 2>&1
  echo "Uploaded $build. It appears in TestFlight once Apple has processed it."
}
main "$@"
