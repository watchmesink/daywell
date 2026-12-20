#!/bin/bash
# Use a clean, booted simulator named "Daywell …" and two Release simulator apps.
# Usage: DEVICE=<UDID> bash scripts/test-upgrade.sh <1.1.3.app> <1.1.4.app>
set -euo pipefail
: "${DEVICE:?Pass the UDID of a fresh Daywell test simulator}"
[[ $# == 2 ]] || { echo "Expected paths to 1.1.3.app and 1.1.4.app" >&2; exit 1; }
old_app=$(cd "$1" && pwd)
new_app=$(cd "$2" && pwd)
cd "$(dirname "$0")/.."
xcrun simctl list devices -j | python3 -I -c '
import json,sys
assert any(d["udid"] == sys.argv[1] and d["name"].startswith("Daywell ") and d["state"] == "Booted"
           for group in json.load(sys.stdin)["devices"].values() for d in group), "Choose a booted simulator named Daywell …"' "$DEVICE"

field() { plutil -extract "$2" raw "$1/Info.plist"; }
bundle=$(field "$old_app" CFBundleIdentifier)
group=$(field "$old_app" DaywellAppGroup)
[[ "$bundle" =~ ^[A-Za-z0-9.-]+$ && "$group" =~ ^group\.[A-Za-z0-9.-]+$ ]]
check_app() {
  [[ "$(field "$1" DTPlatformName)" == iphonesimulator ]]
  [[ "$(field "$1" CFBundleShortVersionString)" == "$2" && "$(field "$1" CFBundleVersion)" == "$3" ]]
  [[ "$(field "$1" CFBundleIdentifier)" == "$bundle" && "$(field "$1" DaywellAppGroup)" == "$group" ]]
}
check_app "$old_app" 1.1.3 11
check_app "$new_app" 1.1.4 12
if xcrun simctl get_app_container "$DEVICE" "$bundle" app >/dev/null 2>&1; then
  echo "This simulator already has the app. Use a fresh Daywell test simulator." >&2
  exit 1
fi

mkdir -p build
work=$(mktemp -d build/upgrade-tests.XXXXXX)
echo "Upgrade test output in $work"
mkdir "$work/Tests"
cp Tests/DaywellUITests/project.yml "$work/"
cp Tests/UpgradeUITests/UpgradeChecks.swift "$work/Tests/"
printf 'let installedBundleID = "%s"\n' "$bundle" > "$work/Tests/Installed.swift"
(cd "$work" && xcodegen generate --quiet)
run_test() {
  xcodebuild -project "$work/DaywellUI.xcodeproj" -scheme DaywellUI -destination "id=$DEVICE" \
    -derivedDataPath "$work/DerivedData" -parallel-testing-enabled NO test \
    -only-testing:"DaywellUITests/UpgradeChecks/$1" -resultBundlePath "$work/$1.xcresult"
  xcrun xcresulttool get test-results summary --path "$work/$1.xcresult" | python3 -I -c '
import json,sys
results = json.load(sys.stdin)
assert results["passedTests"] == results["totalTestCount"] == 1, results'
}
draft_path() {
  local folder
  folder=$(xcrun simctl get_app_container "$DEVICE" "$bundle" groups | awk -v group="$group" '$1 == group {print $2}')
  [[ -n "$folder" ]] || return 1
  printf '%s/Protection/protection-v1.json\n' "$folder"
}

xcrun simctl install "$DEVICE" "$old_app"
check_app "$(xcrun simctl get_app_container "$DEVICE" "$bundle" app)" 1.1.3 11
run_test testSaveDraftIn113
cp "$(draft_path)" "$work/before.json"
# Install over the previous app. Do not uninstall or inject any data.
xcrun simctl install "$DEVICE" "$new_app"
check_app "$(xcrun simctl get_app_container "$DEVICE" "$bundle" app)" 1.1.4 12
cmp "$work/before.json" "$(draft_path)"
run_test testReadDraftIn114
cmp "$work/before.json" "$(draft_path)"
echo "1.1.3 (11) → 1.1.4 (12) passed. Draft unchanged across install and two launches."

# Separately check a configured user without Screen Time access. This file
# was encoded by 1.1.3 with placeholder bytes for all three selection types.
draft=$(draft_path)
example=Tests/UpgradeUITests/example-113.json
trap 'cp "$work/before.json" "$draft"' EXIT
cp "$example" "$draft"
run_test testExistingSelectionWithoutAccessIn114
cmp "$example" "$draft"
cp "$work/before.json" "$draft"
cmp "$work/before.json" "$draft"
trap - EXIT
echo "Existing rules and pending changes preserved with access off. Draft restored."
