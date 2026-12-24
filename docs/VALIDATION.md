# Validation results

## App Blocker 1.1.5 (13) · December 24, 2026

The [release record](../publishing/release-1.1.5.md) links the submission receipt, screenshots and export audit. Xcode 27.3 (27C47), XcodeGen 2.45.4 and iOS 27.3 simulators were used for this release.

| Check | Result |
| --- | --- |
| BlockingCore | All 108 tests passed in both Debug and Release. The optimized run checked 10,000 seeded schedules and edits, plus 3,544 local-day boundaries across 443 time zones. |
| Recovery | Five scenarios passed with simulated clocks and drivers, including delayed callbacks, interrupted updates and time zone changes. |
| Interface | All 15 tests passed on an iPhone 17 Pro in light mode and again on an iPhone SE (3rd generation) in dark mode. The suite uses both the Release app and a separate app with sample activity. |
| Upgrade from 1.1.4 (12) | The iPhone 16 simulator kept the 17-minute limit and 22:00–07:00 block across installation and two launches. The stored document matched byte for byte. The installed name changed to App Blocker. |
| Upgrade from 1.1.3 (11) | A second iPhone 16 simulator upgraded directly to 1.1.5. The 17-minute limit and 12:00–13:00 block appeared on both launches. The draft again matched byte for byte. |
| Saved selection without access | A separate 1.1.3 sample with pending changes stayed intact. The dashboard showed that blocking was off, and the original draft was restored. |
| Signed export | All five bundles passed signature, version, name, distribution profile, Family Controls, App Group, privacy manifest and iPhone-only checks. |
| Store and web | All ten screenshots passed size, RGB and visible text checks. Both sets were read back in order. Public support and privacy links, including earlier URLs, returned the expected content. Layout was checked at 320, 375 and 430 CSS pixels. |

Run `python3 -I scripts/check-store.py` from the repository root to verify the listing limits, keyword overlap, current names and PNG headers. The [upgrade suite](../Tests/UpgradeUITests/UpgradeChecks.swift) runs with a clean simulator and two Release apps. Real Screen Time authorization, selection tokens, callbacks and shields still need a [physical iPhone](DEVICE_VALIDATION.md).

### Changes since 1.1.4

The [accessibility review](ACCESSIBILITY.md) compares build 12 with the follow-up, including the pending-removal wording, remaining audit findings and screenshots at the largest text size.

### Custom minutes and selection size

The [1.1.5 update](../publishing/app-store-listing.md) explains the choices before showing the example. No apps are preselected. The blocking rules are unchanged from 1.1.4. The images below show the setup checks before the rename.

| First screen on an iPhone SE | 17 minutes for one app | 25 minutes for three apps |
| --- | --- | --- |
| <img src="assets/setup/intro.png" width="220" alt="The Set my rules button fits below the example at the default text size"> | <img src="assets/setup/single.png" width="220" alt="Review shows Daily limit and 17 minutes for one sample app"> | <img src="assets/setup/shared.png" width="220" alt="Review shows Shared daily limit and 25 minutes across three sample apps"> |

During testing, the extra sentence pushed the first button below the fold on the SE. The compact artwork now leaves the entire button visible at the standard text size. Review and dashboard copy distinguish a single app or website from a shared limit. A whole category always uses the shared explanation.

- [Selection tests](../Tests/BlockingCoreTests/SelectionTests.swift) cover every pairing of 1, 2, 3, 10 and 50 apps with 1, 17, 25, 30, 65 and 1,440 minutes. Each of the 30 cases produced no monitor before selection, one budget monitor for the current day covering precisely the selected apps, and a fresh allowance at the next reset after a simulated threshold event. A separate boundary check accepted 50 apps, 50 websites and 50 categories together. A 51st item of any one type was rejected.
- The [user interface tests](../Tests/DaywellUITests/SetupTests.swift) type custom values, choose one sample app for 17 minutes or three for 25, and check both the review screen and the dashboard. The simulator fixture supplies the picker and synthetic selections. The first screen and custom-minute editor also run in the Release app.

## Daywell 1.1.4 (12) · December 20, 2026

The [release record](../publishing/release-1.1.4.md) links the signing audit, submitted fields, screenshots and review receipt. Tests ran with Xcode 27.3 (27C47), XcodeGen 2.45.4 and iOS 27.3 simulators. The app deployment target remains iOS 17.4.

| Test | Result |
| --- | --- |
| Baseline Swift package on main | All 93 original tests passed |
| Regression cases added before fixes | Six of the first seven cases reproduced defects, with 14 failing assertions |
| Final debug and optimized packages | 107 tests passed in each configuration, including 14 new tests |
| Extended schedule checks | 10,000 seeded schedules and edits against a minute-by-minute oracle, plus 3,544 local-day boundaries across 443 time zones |
| Recovery audit | Five simulated-driver scenarios passed, including late callbacks, monitor cleanup, travel and recovery with a concurrent threshold |
| iPhone SE (3rd generation) | 13 UI tests passed in dark mode. The landscape case passed again with full-screen capture and an explicit on-screen bounds assertion |
| iPhone 17 Pro | The same 13 UI tests passed in light mode, including the strengthened rotation check |
| Separate Xcode accessibility audit | The automated audit failed with 37 observations in dark mode on the SE and 78 in light mode on the 17 Pro, including repeated findings. The largest-size walkthroughs on the SE completed. See the visual checks below |
| iPhone 16 upgrade | Saved a 17-minute limit and a 12:00–13:00 block in 1.1.3 (11). Installed 1.1.4 (12) in place. Both controls displayed the saved values on two launches. The App Group document remained byte-for-byte identical |
| iPhone 16 without Screen Time access | The Release app read a synthetic 1.1.3 document with an exhausted limit, an overnight block and three queued edits. It opened the dashboard, requested access, disabled edits and kept the file intact. See the wording issue below |
| Damaged simulator App Group file | The app showed recovery controls and left the unreadable file unchanged. The empty test draft was restored and checked byte for byte |
| App and extension builds | Simulator debug and release builds passed. Device archive, App Store export, local package audit and Apple upload succeeded |
| Store and web checks | Five opaque RGB screenshots in each supported upload size, six version fields checked after reload including the support URL. Website layout checked at 320, 375 and 430 CSS pixels. Both old public links returned matching page content after redirects |

### Behavior found and corrected

| Reproduction | Expected behavior now |
| --- | --- |
| Queue a selection removal that waits for a 22:00–07:00 block, reopen at 01:00 and save the same selection | The removal stays at 07:00 that morning |
| Re-save the unchanged scheduled edit in the same interval | Saving does not add another day to the deadline |
| Edit a draft in one time zone and make the first selection after traveling | The first budget starts in the activation time zone. Existing active budgets retain their original reset |
| Use a day whose first valid clock time is 01:00, such as November 4, 2018 in São Paulo | The next day's start is the exact end of that budget. Monitors do not overlap by an hour |
| Open the seven-day report on that date | Earlier days use their own start times. Known history is included |
| Look at the reset message the previous day | The message gives the real local reset when midnight is skipped |
| View 29 minutes and 31 seconds of use with a 30-minute limit | Selected activity displays 29 complete minutes. A short visit, zero use and missing data have distinct displays |
| Try setup on the SE, rotate the device or increase type size | The normal first button fits the portrait SE and the larger layouts can scroll to the actions. The next step is preserved through rotation |

### Scope and repeatability

On the SE and 17 Pro, six cases run against the actual Daywell Release app. They cover draft persistence after relaunch, cancellation, multiple windows, keyboard entry of 0, 1, 1,440 and 1,441, large text, rotation and the optional report form. Seven more use the separately built preview app with sample Screen Time state. They cover the review step, cancellation, a schedule-only rule, a selection without rules, permission loss and retry, failed save, delayed edits, and overlapping restrictions. See [the test source](../Tests/DaywellUITests/SetupTests.swift) and [the result summary](../publishing/evidence/release-1.1.4-submission.json).

The [upgrade suite](../Tests/UpgradeUITests/UpgradeChecks.swift) runs separately. The first two cases use the normal UI, with no fixture injection. The third uses [a 1.1.3 sample](../Tests/UpgradeUITests/example-113.json) with placeholder bytes for apps, categories and websites. The original draft is restored and checked. These tests exercise storage and navigation. They cannot establish that real Screen Time tokens still work on a phone.

**Known wording issue in build 12.** Turn off access with a selection removal queued. The top of the dashboard correctly says “Protection needs access”. The last sentence under Upcoming selection still describes the items as protected. While access is off, iOS cannot enforce those rules. The draft and queued deadlines are intact. This was found during screenshot inspection after submission.

**Large text and contrast in build 12.** At the maximum accessibility text size on the SE, the limit editor title truncates and times can wrap between digits in the dashboard. The screens remained scrollable and the controls were reachable. The separate audit covered ten screen positions per model and also flagged contrast, Dynamic Type and possibly inaccessible text. These observations count repeated controls and system navigation items. The [follow-up report](https://github.com/watchmesink/daywell/blob/codex/daywell-access-followup/docs/ACCESSIBILITY.md) compares the original and revised screenshots. The changes on that branch are outside the uploaded build.

Two initial SE assertions exposed test assumptions. A centered tap put the cursor before a trailing-aligned number, and the form only exposed visible remove controls. The corrected tests verify typed digits and saved windows. Full-device captures replaced app-only snapshots to avoid a rotated-frame crop.

Apple controls individual authorization, the picker, actual usage delivery and shields. A physical phone was unavailable for this release. These remain [device checks](DEVICE_VALIDATION.md). Prior physical-device results below apply to earlier versions only.

```sh
bash scripts/check.sh
DAYWELL_SCHEDULE_SAMPLES=10000 swift test -c release
mkdir -p build/validation
xcrun swiftc Sources/BlockingCore/*.swift scripts/audit-protection.swift -o build/validation/audit-protection
build/validation/audit-protection
DEVICE="<booted dedicated Daywell simulator UDID>" bash scripts/test-ui.sh
DEVICE="<different fresh Daywell simulator UDID>" bash scripts/test-upgrade.sh \
  /path/to/1.1.3/Daywell.app /path/to/1.1.4/Daywell.app
```

The UI scripts require XcodeGen and a fresh simulator whose name starts with `Daywell `. The regular suite installs Daywell and a separate preview app. The upgrade suite takes Release simulator builds 11 and 12 with the same bundle identifier and App Group. It refuses to run over a pre-existing installation. Screenshots, logs, the local signing configuration and the archive stay out of version control.

## Earlier validation history

Recorded on **2026-10-08**.

## Completed

| Check | Result |
| --- | --- |
| Foundation-only core tests | **41 passed, 0 failures** before the selection fixes below; not rerun for this fix |
| iOS Simulator Debug build | **Passed** after the Daywell rename, main app and all four extensions |
| iOS device Debug build, signing disabled | **Passed after the multi-app change**, main app and all four extensions |
| Final iOS device Release build, signing disabled | **Passed before the rename**, main app and all four extensions |
| Simulator installation with ad-hoc signing | **Passed before the rename**, iPhone 17 Pro / iOS 26.5 |
| Simulator launch | **Passed before the rename**, app process launched successfully |
| Onboarding visual inspection | **Passed before the rename**, default schedules and allowance rendered; no shared-storage error with correct simulator signing |
| Extension bundle metadata | **Passed after the rename**, Daywell display names and upgrade-compatible bundle IDs verified in all five bundles; shared-storage keys verified where used |
| Signed iPhone Debug build | **Passed after the multi-app change**, main app and all four extensions |
| Daywell physical iPhone installation | **Passed**, iPhone 16 Pro / iOS 26.7.1; `dev.glebmelnikov.InstaBlock` updated in place and listed as Daywell 1.0 |
| Pre-rename physical iPhone launch | **Passed**, iPhone 16 Pro / iOS 26.7.1; running process confirmed |

Environment: **Xcode 26.6 (17F113)**, **Swift 6.3.3**, **XcodeGen 2.45.4**. The application and package use Swift 5 language mode, with an iOS 17.4 deployment target.

The tests exercise start/end boundaries, overlapping/overnight blocks, DST, a shared schedule and budget for multiple apps, pending allowance and app changes, migration of saved single-app selections, stale/duplicate/future callbacks, callbacks during monitor installation, failed updates, crash recovery, clock changes, missing monitors, unreadable state, and concurrent storage transactions. The earlier suite expected registrations crossing a block start to be rejected. That expectation is superseded by the editable-anytime behavior below: weakening edits are queued instead.

The build emits Apple's informational warning that App Intents metadata extraction was skipped because the app has no AppIntents dependency. No App Intents integration is intended.

Logs and the inspected screenshot are retained locally under `build/validation/` and `build/screenshots/` (ignored by Git).

## Physical-device installation history

The paired **iPhone 16 Pro** was unavailable during the initial implementation pass. In a later installation attempt on the same date, it connected over USB, running **iOS 26.7.1**, with **Developer Mode enabled**.

The connected-device attempt could not install the app:

- Xcode's configured account is a **Personal Team**. The signing build explicitly failed because Personal Teams do not support **Family Controls (Development)**. A paid developer team with the capability is required for the app and its extensions.
- CoreDevice could not mount its developer support image because the **iPhone was locked**. Unlocking the phone is required for device preparation.
- The discovered team and app identifiers have been placed in the Git-ignored `Config/Local.xcconfig`; no personal account configuration is committed. This file must be updated if a different paid team is added.

The failed signing log is retained at `build/validation/phone-signing-attempt.log`. No build has been installed on the physical phone.

After the developer membership purchase, a second attempt found the iPhone connected, but Xcode Accounts still listed only the Personal Team. A fresh build with `-allowProvisioningUpdates` again failed for all five targets because that team does not support Family Controls (Development). The retry log is `build/validation/phone-signing-retry.log`. The Apple Developer account page requires sign-in, so paid membership activation has not yet been verified.

A subsequent retry stopped rejecting Family Controls and instead reported that the team had no registered devices. Building for the connected iPhone with `-allowProvisioningUpdates -allowProvisioningDeviceRegistration` succeeded. The signed app was installed and launched using CoreDevice, and its running process was confirmed. The successful build log is `build/validation/phone-device-build.log`. The earlier signing and locked-device blockers are resolved.

The Daywell multi-app build was signed and installed on the connected iPhone using the same bundle ID. The successful build log is `build/validation/daywell-phone-build.log`. CoreDevice confirmed Daywell 1.0 is installed. The first launch attempt was denied because the phone was locked; launch remains pending until it is unlocked.

## Still pending

The selection-fix build successfully launched on the physical iPhone. Actual Screen Time authorization, usage callbacks, shield presentation, report content, force-quit/reboot behavior, and midnight transitions on a physical device are **not verified**. Timing delays have not been measured. Installation and launch alone are not evidence of these behaviors. The user must authorize Screen Time and select apps on the phone to activate protection.

Interactive editor and activated-dashboard visual checks were not completed: the computer-use surface could not obtain a Simulator window. The editor code compiled successfully; edit restrictions are covered by the core tests.

Follow [signing and installation](SIGNING.md) and complete [the physical-device checklist](DEVICE_VALIDATION.md) before relying on this build for daily blocking. No TestFlight or App Review submission has been made. Family Controls distribution access and local export were subsequently verified as recorded below.

## Multi-app selection fixes

- The editor loads the pending selection when present and initializes only once, preventing picker reappearances from overwriting unsaved choices with active apps.
- Active, draft, and upcoming selections have explicit counts and token-label rows with reserved height. The upcoming card shows the actual queued apps and effective date.
- The editor uses explicit Save/Cancel actions and explains unsupported category/website selections before saving.
- Pure additions apply immediately between blocks. Both persisted exhaustion and compatible in-flight threshold callbacks survive the expanded selection's monitor replacement. Removals and replacements remain deferred.
- Saved state loads even if monitor reconciliation fails; the failure is shown alongside the saved apps instead of leaving the app at its empty defaults.

The signed Debug build passed and was installed in place and launched on the connected iPhone. Build log: `build/validation/daywell-selection-fix-build.log`. Existing assertions were updated for immediate additions; no tests were added or run in this pass. Reading the device's App Group state through CoreDevice failed with `ContainerLookupErrorDomain` code 7, so the reported UI and enforcement behavior still require an on-device check.

## Allowance interface update

“Used today” now renders only in the green status card while authorized and the budget is not exhausted. The report extension uses black text suitable for the green background. Foreground refreshes pick up threshold state from the monitor extension every 15 seconds; Screen Time delivery can still be delayed.

The allowance editor only accepts 1–1,440 minutes and loads any pending increase. New disabled allowances are rejected by core validation. Reconciliation cancels legacy queued disables, preserves finite limits, and restores the 30-minute default for an already-disabled legacy policy without erasing reached-cycle state.

The signed Debug build passed, and CoreDevice confirmed installation and launch on the iPhone. Build log: `build/validation/daywell-allowance-ui-build.log`. Existing assertions were updated; tests were not run. The report's appearance and exhaustion transition have not been observed on the physical screen.

## Ocean sunset artwork

The MIT-licensed ocean sunset from ascii.rest is bundled as a static image for offline display. It appears in the native launch storyboard, the initial loading view, the dashboard status-card background, and the Screen Time shield's supported image slot. White dashboard/report text and a dark overlay replace the former green-card styling. The shield uses matching dark colors; Apple controls its image sizing and layout.

The signed Debug build passed (`build/validation/daywell-ocean-art-build.log`). The compiled launch storyboard, image catalogs, and attribution files were confirmed in the main app and applicable extension. CoreDevice confirmed the updated app installed on the iPhone. Tests were not run; on-device artwork layout and the shield's final image sizing have not been visually confirmed.

The blocking-screen artwork was subsequently reverted at the user's request. The shield again uses its leaf icon, system background, and adaptive text colors. The sunset remains on launch/loading screens and the dashboard. The signed rebuild passed (`build/validation/daywell-shield-revert-build.log`) and CoreDevice confirmed installation on the iPhone.

## Approved icon and optional rules

The user-approved square sunset crop now supplies the Home Screen icon and the shield's image slot (rendered at 3x). Both the dashboard and shield use “The allowance is used for today. It will reset at midnight”. The shield's fallback no longer includes the “Come back” sentence.

Schedules and allowance now share a single card in setup and the dashboard. Either rule can be omitted; absent rules have Add controls instead of empty sections, and usage is hidden without an allowance. Explicit removal replaces the old allowance toggle. Active allowance removal remains queued until the next reset and is displayed under Upcoming changes; before activation, removal is immediate. Reconciliation no longer restores an absent allowance or cancels its removal.

The signed Debug rebuild passed (`build/validation/daywell-icon-rules-build.log`) and CoreDevice confirmed installation on the iPhone. Existing core assertions were adjusted for optional allowances; tests were not run. Actual shield appearance and optional-rule transitions remain unverified on-device.

## Temporary testing reset

Debug builds now include a Testing card with Reset all limits, available even during a block. The dedicated reset operation clears schedules, allowance, exhausted cycles, staged state, pending edits, shields, and owned monitors while preserving selected apps. Fresh generation/cycle IDs discard old threshold callbacks; reconciliation leaves an empty policy unmonitored. The reset does not erase Apple's usage history and is not run automatically at installation.

The signed Debug build passed (`build/validation/daywell-testing-reset-build.log`) and CoreDevice confirmed installation on the iPhone. No tests were added or run. Manual reset behavior on the phone and the Release build have not been checked in this pass; the button and API are guarded by `#if DEBUG`.

The user subsequently confirmed the testing reset worked and requested its removal. The Testing card, model action, and core reset API have been removed entirely. The signed Debug rebuild passed (`build/validation/daywell-remove-reset-build.log`), and CoreDevice confirmed installation on the iPhone. Saved rules were not modified by this update. No tests were added or run.

## Shield icon resolution

The shield's leaf was handed to the system as a bare SF Symbol, which rasterises at body-text size (about 17pt) before the shield upscales it into its icon slot, so it appeared blurry. The symbol is now rendered at 100pt into a 120pt square bitmap at 3x scale and cached before being passed to `ShieldConfiguration`, so the shield receives a 360px image and no longer upscales. The leaf motif, green tint, system background, and adaptive text colors are unchanged.

The signed Debug build passed (`build/validation/daywell-shield-icon-build.log`) and CoreDevice confirmed installation on the iPhone. Tests were not run; the sharper icon has not yet been observed on the physical shield.

## Family Controls distribution and App Store export

On October 8, 2026, Family Controls (Distribution) was confirmed **Assigned** in Apple Developer for the main app and all four Screen Time extensions. The capability was enabled and saved on all five App IDs. Xcode then generated fresh App Store provisioning profiles and successfully created a signed Release archive and local App Store export of version **1.0**, build **1**.

The exported app and all four extensions were checked against their embedded provisioning profiles: Family Controls enabled, shared App Group matching, application identifiers matching, debugging disabled, App Store distribution profiles, and iPhone-only device families. Individual signatures and the app's deep signature verification passed.

Artifacts: `build/Daywell.xcarchive`, `build/AppStoreExport/Daywell.ipa`. Evidence: `build/validation/distribution-archive.log`, `build/validation/distribution-export.log`, `build/validation/distribution-verification.json`, and `build/validation/family-controls-enabled.jpg`.

This export has not been uploaded to App Store Connect or submitted to App Review. These signing checks do not verify the pending physical-device Screen Time behaviors above.

The release was rebuilt after replacing an unsupported open-source claim in the app footer. It was rebuilt again after the user requested removal of the external coffee link and set a $0.99 one-time price. The canonical archive and IPA paths above now contain this latest build. All five bundles passed the profile, entitlement, iPhone-only, and signature checks. Current evidence: `build/validation/distribution-archive-099.log`, `build/validation/distribution-export-099.log`, and `build/validation/distribution-verification-099.json`.

On October 9, 2026, all five development profiles embedded in that Release archive were decoded and confirmed to include the connected iPhone, team `VA23K94D58`, Family Controls, and iPhone-only device families. CoreDevice successfully installed `build/Daywell.xcarchive/Products/Applications/Daywell.app` on the iPhone. Launch was denied because the phone was locked; current-release screenshots have not yet been captured. This installation does not add runtime Screen Time test evidence.

Xcode Organizer's custom App Store Connect upload flow rejected its cached Personal Team as not enrolled in the Apple Developer Program. Refreshing manual profiles completed but did not expose a paid team. No upload occurred. The Apple web session also expired overnight and requires sign-in before the saved store state can be checked again.

After the user restored Apple sign-in and unlocked the phone, CoreDevice successfully launched the current installed Daywell build. Xcode captured its dashboard in `build/screenshots/current/daywell-current.png`, at 1206 × 2622 with no alpha. The screenshot has no simulator banner or shared-storage warning. App Store Connect's live medium Dynamic Island slot accepts these dimensions. Automatic approval review rejected uploading the capture because it contains on-device app selection and usage information; specific user approval is pending. No screenshot upload occurred at that point; the subsequent binary-upload attempt and packaging correction are recorded below. The listing's saved text and populated, browser-valid review-contact phone survived the expired session. Mac and Vision Pro compatibility distribution were disabled and the Pricing and Availability page displayed **Saved**; evidence is `build/validation/availability-iphone-only.jpg`.

## User-reported physical-device test

On October 8, 2026, the user confirmed that Daywell was tested on a physical iPhone. The individual results and callback delays from `DEVICE_VALIDATION.md` were not provided, so the detailed acceptance matrix remains unrecorded. This confirmation clears the user's requested publishing step; any known failure should be resolved before submission.


## Editable rules and Upcoming changes — October 8, 2026

Removed the schedule-active edit prohibition from both the UI and core. All editors remain available during a scheduled block. Lower allowances, added apps, and schedules covering all currently blocked minutes apply immediately; allowance increases/removal, app removals, and schedules freeing blocked minutes are queued. Mixed app replacements protect additions immediately and defer removals. Schedule/app changes capture the next reset or the end of occurrences spanning that reset as a fixed deadline, avoiding indefinite deferral under full-day coverage.

Upcoming changes now includes queued schedules, target allowance, target app selection, effective dates, and cancellation. Editors initialize from queued values once per presentation. Cancelling pending changes retains immediate strengthening. The optional persisted schedule field is backward compatible with existing saved documents.

The periodic status refresh no longer disables editing or reinstalls monitors. Foreground reconciliation finishes before a save starts, and revision checks discard stale refresh results.

The signed Debug build succeeded, and CoreDevice confirmed installation and launch on the connected iPhone. Build log: `build/validation/daywell-editing-build.log`. Existing test assertions were updated for the new semantics; automated tests were not run in this pass. Physical interaction, midnight/overnight transitions, and iOS callback timing remain to be checked on this build. Earlier test counts in this document are historical.

## ExtensionKit packaging correction — October 9, 2026

After Xcode sign-in recognized the paid team, the build-1 upload reached Apple and was rejected with error 91179: ActivityReport must use ExtensionKit, embed under `Extensions/`, and declare `EXAppExtensionAttributes`. The installed Xcode Device Activity Report template confirms this format. Updated `project.yml` to use `extensionkit-extension`, replaced the report plist keys, and regenerated the project. Version plist values now use the build settings for all five targets; version is 1.0, build 2.

Signed archive and App Store export succeeded: `build/Daywell-build2.xcarchive` and `build/AppStoreExport-build2/Daywell.ipa`. All five exported bundles passed signature verification, iPhone-only device family, Family Controls and App Group entitlement/profile matching, distribution-only signing, team ID, bundle identifier, and version checks. ActivityReport exists only under `Extensions/`, has the correct ExtensionKit attributes, and has no `NSExtension` key. Evidence: `build/validation/distribution-verification-build2.json`, `distribution-archive-build2.log`, and `distribution-export-build2.log`. Xcode Organizer confirmed **Daywell 1.0 (2) uploaded**, followed by **Uploaded to Apple**, at 10:38 on October 9. Evidence: `build/validation/xcode-upload-build2-complete.png`. App Store Connect’s TestFlight Build Uploads table confirms **version 1.0, build 2 — Processing**, uploaded October 9 at 10:38 AM. Evidence: `build/validation/testflight-build2-processing.jpg`. Processing has not yet completed and the app has not been submitted for review. No runtime source changes or new physical-device test claims are made for this configuration fix.

## Free release pricing — October 9, 2026

At the user’s request, App Store Connect’s global price schedule was changed from $0.99 to $0.00, effective immediately. The saved current-price popover lists zero prices across all 175 territories. Evidence: `build/validation/pricing-free-confirmed.jpg`. Publishing text and the public privacy page now describe a free app; the updated public Site deployment succeeded (version 4). The Free Apps Agreement is active, so the unfinished Paid Apps Agreement is no longer a release blocker for this app with no in-app purchases. EU trader-status compliance remains required for EU availability. Price changes are store metadata and require no new binary; build 1.0 (2) remains the uploaded build.

## Store readiness check — October 9, 2026

The browser now shows EU DSA compliance Active and the existing non-trader declaration selected. No compliance declaration was changed in this pass. Build 1.0 (2) is attached to the store version; three iPhone screenshots are saved. Add for Review failed with only the unpublished app-privacy information requirement reported. The final Data Not Collected publication dialog is open pending explicit user confirmation of Apple’s accuracy/legal declaration; no review submission occurred.

## Successful App Review submission — October 9, 2026

The user published the Data Not Collected privacy label, resolving the earlier Add for Review validation error. Version 1.0, build 2 was submitted at 11:16 AM by Gleb Melnikov. App Store Connect confirmed “1 Item Submitted” and the review detail shows Waiting for Review. Submission ID: `99686a9d-e6a2-4686-98fd-514a9d72a3db`. Automatic release after approval is selected. Evidence: `build/validation/app-review-submitted.jpg` and `build/validation/app-review-waiting.jpg`. This supersedes earlier processing and not-submitted status entries; the app is not yet publicly released.

Apple’s Included Assets → App Icon preview visibly contains the correct sunset icon from build 2, despite the generic header placeholder. Evidence: `build/validation/app-store-icon-confirmed.jpg`. No icon rebuild or replacement was needed.


## Categories and websites — October 13, 2026

The picker now accepts apps, whole categories, and websites, including website-only and category-only selections. Active and upcoming choices display every selected kind. Schedules and the shared allowance carry all three token kinds; each shield layer updates applications, web domains, application categories, and web-domain categories. Websites shielded through a category use the custom shield configuration. This supersedes the earlier app-only selection restriction.

Schema version 3 preserves existing version 1 and 2 app-only documents, pending changes, and exhausted allowance state. Additions apply immediately; removals retain every existing token kind until their deadline, including overnight blocks.

All 53 portable tests passed, including 12 new regressions for mixed selections, category-only and website-only schedules/allowances, exhausted-budget retention, overnight removals, transactional rollback, and persistence migration. The app and all four extensions built successfully for the iOS simulator. Logs: `build/validation/daywell-selection-tests.log` and `build/validation/daywell-selection-build.log`. Actual category/domain shielding, browser support, and reported usage still need physical-device validation on this build.


## Sunset in light mode — October 13, 2026

Light mode now uses a separate warm pastel halftone sunset movie and matching static fallback. The original dark movie and PNG are byte-for-byte unchanged (SHA-256 `89f89fedb74abbc8f18fa3ebe75e4a413b52f7906635bef38ece0f58e4379f31` and `c0a612670df0933afe88df02e8faede327203281352693311c12418b36b03c61`). The loading view follows the selected theme, and changing themes swaps the player without restarting the app.

The app and all extensions built successfully for the iPhone 17 Pro simulator. Screenshots confirmed the light layout and moving artwork, and a live switch restored the original dark animation. The light movie is a silent 1200×600 H.264 loop at 15 fps for 29 seconds. Evidence: `build/ui-verification/sunset-light-a.png`, `sunset-light-b.png`, and `sunset-dark-switch.png`; build log: `build/validation/daywell-light-sunset-build.log`.


## Matching Home Screen icons — October 13, 2026

The default light app icon now uses the same crop of the pastel sunset as the light animation. The original icon is bundled as the iOS dark appearance and remains byte-for-byte unchanged (SHA-256 `164bca3be2d71ce599b8922773082add64ca14790b74454aa3152cb7213c011f`). Both icon PNGs are opaque RGB at 1024×1024.

The simulator build passed. `assetutil` confirmed an AppIcon default rendition from `DaywellIconLight.png` and a `UIAppearanceDark` rendition from the original `DaywellIcon.png` in the compiled catalog. The installed light icon was visually checked on the Home Screen. Home Screen icon style is an independent iOS setting; Automatic follows system appearance, while choosing Light or Dark overrides it. Earlier iOS versions use the default light icon. Build log: `build/validation/daywell-light-icon-build.log`.


## First-launch schedules and usage label — October 13, 2026

Fresh installs now start with no scheduled blocking windows and keep the 30-minute shared allowance. The setup card offers Add daily blocks. Persisted schedules still decode from storage, and reconciliation preserves user-chosen windows. Schedule tests use explicit fixtures rather than depending on onboarding defaults.

The usage report no longer shows an Updated timestamp. Used today and its duration remain, with a waiting message when Screen Time data is unavailable.

All 54 core tests passed, including fresh storage, allowance-only activation (midnight plus two budget monitors), and persistence of subsequently chosen schedules. The app and all extensions built successfully. A clean install in the separate Daywell First Launch iPhone 17 Pro simulator was visually checked: no prefilled schedules, 30-minute allowance, and Add daily blocks. Existing simulator data was retained. Evidence: `build/ui-verification/first-launch-no-schedules.png`; logs: `build/validation/daywell-onboarding-tests.log` and `daywell-onboarding-build.log`.


## Scroll title and light artwork contrast — October 13, 2026

The Daywell navigation title hides after scrolling down and reappears at the top. Its toolbar view keeps the same layout while changing visibility, avoiding a header-height shift. Native simulator swipes confirmed the visible, hidden, and restored states in `build/ui-verification/title-scroll-check.png`.

The light sunset uses slightly stronger halftone ink for clearer clouds, sunlight, and water. The light movie, still fallback, and matching light icon were regenerated. The dark movie, still image, and icon retain their previously recorded hashes. The app and all extensions built successfully; the updated app is running in the simulator. Build log: `build/validation/daywell-scroll-contrast-build.log`.


## Full-width pastel artwork and adaptive startup — October 13, 2026

The light scene now has deeper ink and a wider range of halftone sizes for stronger cloud, shoreline, and wave definition, while retaining its pastel sky and water. The native launch storyboard and SwiftUI loading view share light/dark artwork and background assets. The build number advances to 4: simulator launch rendering kept stale catalog resources under the previous build number, and a new version resolved the missing image and incorrect dark background without resetting app data.

Artwork on onboarding, the dashboard, loading, and native launch fills the screen width at its original 2:1 proportions. The framed/cropped dashboard image and side margins are removed. Top and bottom fades blend into the surrounding page, while the center stays fully visible. Text and usage colors follow the theme. The launch stills contain matching baked fades; the original dark movie, source still, and icon retain their recorded hashes.

The app and all extensions built successfully (`build/validation/daywell-full-width-build.log`). Actual simulator captures verify native launch and onboarding in both appearances (`build/ui-verification/full-width-launch-{light,dark}.png` and `full-width-onboarding-{light,dark}.png`). The actual dashboard and loading view sources were also rendered in a temporary simulator preview with a fixture model; captures are `full-width-dashboard-{light,dark}-preview.png` and `full-width-loading-{light,dark}-preview.png`. The temporary preview app was removed. Daywell is installed and running in light mode. No blocking logic changed in this visual update; the prior 54 passing core tests remain the latest core test result.

## Shield, usage, and dashboard fixes — October 18, 2026

The shield delegates its primary button label and fill to iOS defaults, while every action still closes the blocked app. The Home Screen icon uses the original dark artwork in both default and dark appearances, following the requested fallback because Home Screen appearance can override the system theme. Asset compilation passed and both compiled icon renditions have identical image digests (`build/validation/icon-fallback/renditions.json`).

Selected usage now sums filtered application/site activity rather than the device-wide segment duration. A smaller unfiltered report displays total screen time. Each compares today against the previous seven complete local-calendar days, using green for reductions and red for increases. Missing history and zero baselines do not produce invented percentages. Reports remain visible during blocks and without an allowance. Token labels sort by their canonical encoded bytes, and the dashboard navigation title and decorative sun are removed.

All **62 portable tests passed**, including eight usage-comparison regressions for missing/zero data and daylight-saving changes (`build/validation/daywell-bugfix-tests.log`). The signed app and all four extensions built successfully (`build/validation/daywell-bugfix-phone-build.log`). Light/dark simulator previews using the actual dashboard and report views confirmed the layout, typography, colors, and removed elements with explicit mock measurements (`build/bugfix-preview/screenshots/dashboard-{light,dark}.png`). These previews do not validate live Screen Time values or native shields.

CoreDevice confirmed **Daywell 1.1 (6)** installed on the connected iPhone 16 Pro running iOS 27.2, and the app's deep signature verification passed. Evidence: `build/validation/daywell-bugfix-install.json` and `daywell-bugfix-installed-app.json`. Launch was denied because the phone was locked (`daywell-bugfix-launch.json`). Native shield appearance, live usage totals, and on-device scrolling remain pending manual verification.

## Dashboard simplification and scrolling — October 18, 2026

The dashboard icon carousel and selected-activity percentage are removed. The blocked-activity card retains its selection count and Change action; the smaller total-screen-time report retains its seven-day comparison. Selected activity now requests only today's data and uses a shorter report frame.

Both read-only report hosts disable hit testing to pass swipes to the dashboard. The periodic timeline contains only status text instead of artwork, reports, and cards. Storage refreshes publish document, access, loading, and error state only when changed, avoiding redundant redraws during scrolling. Report dates update on foregrounding and significant time changes.

The signed app and extensions built successfully, passed deep signature verification, and **Daywell 1.1 (7) was installed and launched** on the connected iPhone. Evidence: `build/validation/daywell-scroll-fix-{build.log,install.json,launch.json,installed-app.json}`.

Three XCTest UI checks passed on the iPhone 17 Pro simulator: swipes starting on selected usage in light mode and total screen time in dark mode moved the page; a swipe beginning on the lower card retained its position within two points after a 17-second wait through a status update. The temporary fixture uses the actual dashboard/report layout with mock measurements. Result bundle: `build/bugfix-preview/ScrollValidation.xcresult`; log: `build/bugfix-preview/scroll-validation.log`. These checks do not reproduce Apple's remote Screen Time report process, so physical-device scrolling still needs confirmation. Core rule/statistics code is unchanged; its latest suite remains 62 passing tests from the preceding fix.

## App Store release 1.1.1 — October 18, 2026

All **62 core tests passed again** for the release (`build/validation/daywell-release-tests.log`). The signed Release archive and App Store IPA export succeeded for **1.1.1 (8)**. The exact exported IPA passed signature, App Store profile, Family Controls, shared App Group, version, iPhone-only, and ExtensionKit packaging checks on all five bundles; see [the sanitized audit](../publishing/evidence/release-1.1.1-build8-audit.json).

Apple accepted the upload and processed it as **VALID**. Release notes, reviewer instructions, and all 12 refreshed screenshots were saved and read back; screenshot checksums matched and each asset processed as **COMPLETE**. The release was submitted at **15:23:20 UTC** and read back as **WAITING_FOR_REVIEW**, with automatic release after approval. [Submission evidence](../publishing/evidence/release-1.1.1-submission.json) and [PR #3](https://github.com/watchmesink/daywell/pull/3) preserve the release status and source changes.

## Protection audit and Share problem — October 26, 2026

The [protection audit](PROTECTION_AUDIT.md) records three additional reproduced failure paths: monitor-capacity recovery after interrupted post-commit cleanup, a mismatch between the foreground dashboard and installed shields after delayed boundary callbacks, and inaccurate midnight wording after a time-zone change. The standalone `scripts/audit-protection.swift` harness reproduced all three using temporary repositories, simulated clocks, and a driver enforcing the 20-monitor limit. Evidence: `build/validation/daywell-protection-audit.log`. Enforcement logic was not changed.

**All 72 portable tests passed**, including ten new diagnostic checks covering rotation, concurrent writers, interrupted records, token/error redaction, a threshold delivered during activation, rejection reasons, and protection continuing with busy or unavailable diagnostic storage. The app and all four extensions built successfully for the simulator. Both unsigned compilation and a runnable ad-hoc signed build passed; the final build log is `build/validation/daywell-diagnostics-final-build.log`.

The actual app was installed on a separate iPhone 17 Pro / iOS 26.5 QA simulator. An XCTest UI flow opened Share problem before Screen Time authorization, entered a description and “0 min,” opened the native share sheet with a JSON attachment, and cancelled back to the app. The flow passed in dark mode with normal storage and in light mode with intentionally malformed protection state. The latter exported the state-read error and existing history, left the malformed state byte-for-byte unchanged, and then restored the simulator's original state. No report was sent to a recipient.

Result bundles: `build/validation/daywell-diagnostics-ui-final.xcresult` and `build/validation/daywell-diagnostics-corrupt-state-ui.xcresult`. Exported form/share-sheet screenshots were visually checked in `build/validation/daywell-diagnostics-ui-screenshots/` and `build/validation/daywell-diagnostics-corrupt-state-screenshots/`. The actual exported JSON files were parsed and inspected: `daywell-diagnostics-sample-report.json` and `daywell-diagnostics-corrupt-state-report.json` under `build/validation/`.

Native callback delivery and an on-device premature threshold were not reproduced by these simulator/core checks. An instrumented build must be installed before future incidents can supply callback history. No physical iPhone installation or App Store submission was performed in this pass.

## Additional callback rollback audit — October 27, 2026

The standalone protection audit now reproduces a fourth defect: an accepted current-day threshold can be discarded when repairing lost registrations if installing the following day's monitor fails. The diagnostic trail retains the staged acceptance and rollback. Persisted active state and the applied decision remain unblocked, including after a later successful registration; a subsequent threshold callback restores exhaustion.

All four audit reproductions completed successfully using temporary repositories, simulated clocks, and a bounded fake driver. Output: `build/validation/daywell-protection-audit-2026-10-27.log`. The new case and its limitations are documented in [the protection audit](PROTECTION_AUDIT.md). Only the audit harness and investigation documentation changed in this pass; no additional enforcement or sharing implementation changes required a new app build.

## Protection recovery fixes — October 27, 2026

Fixed the confirmed application defects from the audit: obsolete monitor generations are retired before replacement, compatible thresholds survive rollback and interrupted-stage recovery, foreground polling reconciles missed schedule/reset callbacks, and exhaustion messages use the saved reset instant in the current local time zone. Report dates also advance when reconciliation rotates the budget cycle. A related crash-recovery loss of staged thresholds was found and fixed during this pass. Incompatible staged selections/shorter allowances cannot exhaust the retained policy.

**All 93 core tests passed**, including 21 new recovery, threshold-transfer, and reset-copy regressions. The recovery cases were first run against the previous implementation and failed on capacity cleanup, rollback threshold retention, and interrupted-stage recovery; they passed after the fixes. Additional cases cover retention through a subsequent registration failure, stale-day rejection, all token kinds, full cycle identity, time-zone travel, a 25-hour day, missing reset dates, and unchanged-plan reconciliation without monitor re-registration. Evidence: `build/validation/daywell-protection-fixes-tests.log`.

The standalone audit now verifies five corrected scenarios, with all checks passing (`build/validation/daywell-protection-fixes-audit.log`). The signed simulator app and all four extensions built successfully (`build/validation/daywell-protection-fixes-build.log`). The reusable store-preview workflow was also repaired to copy the new sharing dependencies and keep the status clock deterministic; its simulator build passed (`build/validation/daywell-protection-fixes-preview-build.log`).

The corrected app was installed in place on the existing iPhone 17 Pro / iOS 26.5 simulator, preserving its data. The actual-app UI flow passed: startup remained accessible, Share problem accepted a description and displayed usage, the native share sheet received a JSON attachment, and cancellation returned to the app. No report was sent. Result bundle: `build/validation/daywell-protection-fixes-ui.xcresult`; log: `build/validation/daywell-protection-fixes-ui.log`.

These checks verify application behavior with simulated clocks/callbacks and simulator UI. They do not reproduce the original reported premature iOS threshold on a physical iPhone. That incident remains instrumented for a future device report; no claim is made that Apple's callback/accounting issue has been fixed. No physical-device installation or App Store submission was performed.

## Release candidate 1.1.2 (10) — October 27, 2026

The signed Release archive and App Store IPA export passed. The exact final IPA passed strict signatures, distribution profiles, Family Controls, shared App Group, version/build, iPhone-only, and ExtensionKit packaging checks across all five bundles. Each bundle also contains the required-reason privacy manifest for optional bug-report uptime (`3D61.1`) and own-container file metadata (`C617.1`). Sanitized evidence: [build 10 audit](../publishing/evidence/release-1.1.2-build10-audit.json).

The simulator app built and the actual-app UI test passed with a new assertion verifying that device uptime is displayed before the user opens the share sheet. The disclosure screenshot was visually checked. Result bundle: `build/validation/daywell-1.1.2-build10-ui.xcresult`; screenshot directory: `build/validation/daywell-1.1.2-build10-ui-screenshots/`. Core behavior is unchanged from the 93-test protection-fix suite.

Apple accepted final build 10. The initial accepted build 9 was superseded before App Review to add the required privacy declarations and visible uptime disclosure. The matching public privacy policy was published as Site version 6. Apple processed build 10 as **VALID**. Version 1.1.2 (10) was submitted at **16:28:19 UTC** and read back as **WAITING_FOR_REVIEW**, with automatic release after approval. [Submission evidence](../publishing/evidence/release-1.1.2-submission.json) and [PR #5](https://github.com/watchmesink/daywell/pull/5) record the release state.
