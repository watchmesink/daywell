<img src="docs/assets/icon.png" alt="Daywell icon" width="96">

# Daywell

<a href="https://buymeacoffee.com/glebmelnikov"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy me a coffee" width="180"></a>

**Set your own daily limit for one app or several.**

Daywell is a free, open-source app blocker for iPhone. Choose apps, categories or websites, then set a shared daily limit or block them on a schedule. Apple’s Screen Time APIs apply the rules.

No subscription, account, analytics, advertising, or server. Built with SwiftUI for iOS 17.4 and later.

[Download on the App Store](https://apps.apple.com/app/id6820666833) · [Support](https://daywell-support.melnikovglebdm.chatgpt.site/support) · [Privacy](https://daywell-support.melnikovglebdm.chatgpt.site/privacy) · [Report an issue](https://github.com/watchmesink/daywell/issues)

## Screenshots

This branch previews the next update with sample selections and activity. [View all five screenshots](publishing/next-update/screenshots/contact-sheet.png) or see [the submitted 1.1.4 screenshots](publishing/screenshots/contact-sheet.png).

<p>
  <img src="publishing/next-update/screenshots/6.3-inch/02-shared-limit.png" alt="First run explaining that you set the limit and choose one app or several" width="250">
  <img src="publishing/next-update/screenshots/6.3-inch/05-privacy.png" alt="Set a daily limit or block apps on a schedule before granting Screen Time access" width="250">
  <img src="publishing/next-update/screenshots/6.3-inch/01-bedtime.png" alt="Dashboard with a custom 45-minute limit and the next scheduled block" width="250">
</p>

## Features

- Block selected apps, whole categories, and websites during up to seven daily windows, including overnight schedules.
- Set one shared daily allowance across all selected apps, categories, and websites.
- Use scheduled blocks, an allowance, or both.
- See today's selected activity, smaller total screen time with its change against the previous seven-day average, and upcoming rule changes on the dashboard.
- See when a rule change will apply before saving it.
- Keep app selections and activity on your device.

Daywell uses original code and design, built with SwiftUI and Apple's Screen Time APIs. The source and app icon are [MIT licensed](LICENSE).

The ocean-sunset artwork is adapted from [ascii.rest](https://ascii.rest/ocean-sunset/) by bas3line under its MIT license; see [artwork attribution](docs/ARTWORK.md).

## Your starting routine

1. Tap **Set my rules** after the example. Nothing is selected yet.
2. Tap **Edit** to pick a preset or type a limit of 1 to 1,440 minutes per day. For a schedule, tap **Add daily blocks**, set the hours and save. You can also remove the daily limit.
3. Tap **Continue** to open Apple’s Screen Time request. After granting access, tap **Choose apps & websites**. Expand a category to choose individual items. Whole categories and websites also work.
4. Review the selection and rules. Tap **Activate protection** to start. If you have no rules, **Save selection** keeps the selection without blocking anything.

| Rule | Default |
| --- | --- |
| Daily blocks | None until added |
| Shared daily limit | 30 minutes total across all selected activity and sessions |

Pick just Instagram and only your time there counts. Or, for example, set 25 minutes for Instagram, TikTok and Threads. Spend 10 minutes on Instagram and 5 on TikTok and you have 10 left for any of the three. When your time runs out, iOS blocks your selection until the next reset.

A scheduled block applies even if you have time left. The blocking screen offers only the native button to close the blocked app.

- Edit your selection, daily windows, and the allowance at any time, including during a scheduled block.
- Overnight and overlapping windows are supported. Each window must span at least 15 minutes.
- Schedule edits that retain all existing blocked minutes apply immediately. Edits that free blocked time are saved for the next day, after any occurrence spanning midnight ends.
- Use daily blocks, a shared daily allowance, or both. The combined rules card shows only configured rules, with controls to add missing ones.
- Allowance reductions apply immediately. Once protection is active, increases or removal take effect at the next budget reset and appear under Upcoming changes. Draft rules can be removed immediately before activation.
- Adding apps, categories, or websites applies immediately without resetting the shared allowance. Removals take effect the next day, after any occurrence spanning midnight ends. Mixed replacements add now and remove later. Upcoming changes shows the target rules and selection, effective dates, and a cancel action; editors reopen with the queued values.
- Today's use includes earlier activity reported by iOS, including activity before initial setup or a monitoring repair.
- Any installed apps can be selected, including Instagram, TikTok, X, and Threads. Up to seven windows leave enough iOS monitor slots to register a replacement before retiring the previous configuration.

**Platform boundary:** the device owner can bypass protection by uninstalling Daywell or revoking Screen Time access in Settings. App signing must remain valid. iOS controls delivery of monitoring callbacks; blocking and usage reporting can be delayed. This is not an unbreakable device-management lock.

If protection behaves unexpectedly, tap **Share problem** at the bottom of the app. Add what happened and share a diagnostic report using the iOS share sheet. Reports include recent blocking events and settings, with selected app and website identities omitted from the automatic logs. Nothing is uploaded automatically.

## Build and install

Requires macOS, Xcode with the iOS 26.4 SDK or newer, and an iPhone running iOS **17.4 or later**. The project has no third-party runtime dependencies. Version 1.1.4 was built with Xcode 27.3 and XcodeGen 2.45.4.

1. Copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig`.
2. Set your Apple Developer **Team ID**, a unique bundle prefix, and a matching App Group. The local file is ignored by Git.
3. Open `Daywell.xcodeproj`, select the **Daywell** scheme and your connected iPhone.
4. Confirm automatic signing, Family Controls, and the shared App Group on the app and extensions. See [the signing guide](docs/SIGNING.md).
5. Build and run. Follow [Your starting routine](#your-starting-routine).

The checked-in Xcode project can be opened directly. After changing targets or adding source files, regenerate it from `project.yml`:

```sh
xcodegen generate
```

The simulator is useful for inspecting the interface. It cannot establish that Screen Time enforcement works on a real iPhone. Follow the [device validation checklist](docs/DEVICE_VALIDATION.md) before relying on the app.

## Tests and builds

Run the portable rule, persistence, and monitor coordination tests:

```sh
swift test
```

Compile the app and all four extensions without signing:

```sh
xcodebuild -project Daywell.xcodeproj -scheme Daywell \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build/DerivedData CODE_SIGNING_ALLOWED=NO build
```

`bash scripts/check.sh` runs the tests and simulator build together. [Validation results](docs/VALIDATION.md) distinguish completed checks from pending physical-device checks.

Use `DAYWELL_SCHEDULE_SAMPLES=10000 swift test -c release` to repeat the extended schedule test. For XCUITest, use a dedicated booted simulator named with the prefix `Daywell `. The suite edits the simulator's draft and installs a separate preview app with sample activity.

```sh
DEVICE="<simulator UDID>" bash scripts/test-ui.sh
```

## Project layout

| Location | Responsibility |
| --- | --- |
| `App/` | SwiftUI setup, dashboard, rule editors, and app icon |
| `Sources/BlockingCore/` | Calendar rules, pending edits, persistence, transactional monitor replacement |
| `Shared/` | Apple's Screen Time adapter and shared report context |
| `Extensions/` | Device activity monitor, shield appearance, close-only shield action, usage report |
| `Tests/BlockingCoreTests/` | Tests using a controlled clock and fake monitor driver |
| `Config/` | Build settings, generated Info plists, and entitlements |

See [architecture and limitations](docs/ARCHITECTURE.md) for scheduling, recovery, privacy, and time-zone behavior.

## Publishing

The [App Store release kit](publishing/README.md) contains Family Controls distribution setup, listing copy, review notes and release status. See the [validation record](docs/VALIDATION.md) for what was tested and what requires a physical iPhone.
