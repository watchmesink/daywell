#!/bin/bash
# Test only on a dedicated, freshly created simulator. The tests edit a draft.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${DEVICE:?Pass the UDID of a dedicated Daywell test simulator}"
xcrun simctl list devices -j | python3 -I -c '
import json,sys
assert any(d["udid"] == sys.argv[1] and d["name"].startswith("Daywell ") and d["state"] == "Booted"
           for group in json.load(sys.stdin)["devices"].values() for d in group), "Choose a booted simulator named Daywell …"' "$DEVICE"
work=build/ui-tests
mkdir -p "$work/Tests"
cp Tests/DaywellUITests/project.yml "$work/"
cp Tests/DaywellUITests/*.swift "$work/Tests/"
app=${DAYWELL_APP:-build/UISim/Build/Products/Release-iphonesimulator/Daywell.app}
if [[ -z "${DAYWELL_APP:-}" ]]; then
  xcodebuild -quiet -project Daywell.xcodeproj -scheme Daywell -configuration Release \
    -destination "id=$DEVICE" -derivedDataPath build/UISim CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- build
fi
bundle=$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")
[[ "$bundle" =~ ^[A-Za-z0-9.-]+$ ]] || exit 1
printf 'let installedBundleID = "%s"\n' "$bundle" > "$work/Tests/Installed.swift"
xcrun simctl install "$DEVICE" "$app"
DEVICE="$DEVICE" PREVIEW_ONLY=1 bash scripts/make-store-captures.sh
(cd "$work" && xcodegen generate --quiet)
xcodebuild -project "$work/DaywellUI.xcodeproj" -scheme DaywellUI -destination "id=$DEVICE" \
  -derivedDataPath "$work/DerivedData" -parallel-testing-enabled NO test "$@"
