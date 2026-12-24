#!/bin/bash
# Use a clean, booted simulator named "Daywell …" and two Release simulator apps.
# Usage: DEVICE=<UDID> bash scripts/test-upgrade.sh <1.1.3.app|1.1.4.app> <1.1.5.app>
set -euo pipefail
: "${DEVICE:?Pass the UDID of a fresh Daywell test simulator}"
[[ $# == 2 ]] || { echo "Expected paths to the previous and current simulator apps" >&2; exit 1; }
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
old_version=$(field "$old_app" CFBundleShortVersionString)
case "$old_version" in
  1.1.3) old_build=11; save_test=testSaveDraftIn113; schedule="12:00 to 13:00" ;;
  1.1.4) old_build=12; save_test=testSaveDraftIn114; schedule="22:00 to 07:00" ;;
  *) echo "Expected a 1.1.3 or 1.1.4 baseline" >&2; exit 1 ;;
esac
check_app "$old_app" "$old_version" "$old_build"
check_app "$new_app" 1.1.5 13
[[ "$(field "$old_app" CFBundleDisplayName)" == Daywell ]]
[[ "$(field "$new_app" CFBundleDisplayName)" == "App Blocker" ]]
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
printf 'let installedBundleID = "%s"\nlet expectedSchedule = "%s"\n' "$bundle" "$schedule" > "$work/Tests/Installed.swift"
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
check_app "$(xcrun simctl get_app_container "$DEVICE" "$bundle" app)" "$old_version" "$old_build"
run_test "$save_test"
cp "$(draft_path)" "$work/before.json"
# Install over the previous app. Do not uninstall or inject any data.
xcrun simctl install "$DEVICE" "$new_app"
installed=$(xcrun simctl get_app_container "$DEVICE" "$bundle" app)
check_app "$installed" 1.1.5 13
[[ "$(field "$installed" CFBundleDisplayName)" == "App Blocker" ]]
cmp "$work/before.json" "$(draft_path)"
run_test testReadDraftAfterUpgrade
cmp "$work/before.json" "$(draft_path)"
echo "$old_version ($old_build) → 1.1.5 (13) passed. Draft unchanged across install and two launches."

# Separately check a configured user without Screen Time access. This file
# was encoded by 1.1.3 with placeholder bytes for all three selection types.
draft=$(draft_path)
example=Tests/UpgradeUITests/example-113.json
trap 'cp "$work/before.json" "$draft"' EXIT
cp "$example" "$draft"
run_test testExistingSelectionWithoutAccess
cmp "$example" "$draft"
cp "$work/before.json" "$draft"
cmp "$work/before.json" "$draft"
trap - EXIT
echo "Existing rules and pending changes preserved with access off. Draft restored."
