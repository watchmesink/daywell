# Daywell 1.1.4 (12)

[App Review submission](https://appstoreconnect.apple.com/apps/6820666833/distribution/reviewsubmissions/details/abe9eece-89ca-4cb9-9277-9b08befeb31e) · [Submitted fields and checksums](evidence/release-1.1.4-submission.json) · [Test results](../docs/VALIDATION.md)

Apple received one item, iOS 1.1.4 (12), on December 20, 2026 at 13:44 UTC (14:44 Berlin). App Store Connect showed **Waiting for Review** for the submission and the version. Automatic release to all users after approval is enabled. The existing rating is retained. The public US listing was still 1.1.3 when checked shortly after submission.

## What changed

- New installs start with an empty selection. The walkthrough uses Instagram and TikTok to show how time adds up. People choose a daily limit, a schedule or both, grant Screen Time access, then pick one app or several, websites or whole categories. They review the rules before activating them. Existing saved selections open the dashboard.
- The dashboard distinguishes selected usage from the iPhone total. It shows when a block starts or ends, including the case where a scheduled block and the daily limit both apply.
- The editors show when a proposed change will take effect. Re-saving an unchanged overnight edit keeps the original deadline. Day boundaries and comparisons handle time zones that skip midnight. A draft can travel before its first activation.
- Permission and save errors remain visible. Missing access no longer looks like active protection. A failed settings read offers recovery without starting an empty setup.
- The editable daily limit accepts 1 to 1,440 minutes. Its initial value is 30 minutes. App Group storage, bundle identifiers and the 17.4 minimum OS are unchanged.

## Distribution

The [implementation](https://github.com/watchmesink/daywell/commit/47ea0289e8d38ce8d0a3d51edaf09e84edbe9c5d) is based on `37b6d5b`. The app and four extensions were archived as 1.1.4 (12). The [local App Store export audit](evidence/release-1.1.4-build12-audit.json) verified signatures, entitlements, distribution profiles, privacy manifests, iPhone-only targeting and the report extension's location. Xcode warned about the ExtensionKit intermediate path. Both the archive and the export contain `Extensions/ActivityReport.appex`.

Xcode uploaded from that archive with build-number management disabled. It reported success at 13:32:42 UTC. The audit checksum identifies the separately exported local IPA. Apple made build 12 selectable, the saved build was read back after a reload and the submission receipt confirmed 1.1.4 (12).

The [US listing](1.1.4/app-store-listing.md) uses **Daywell: Stop Scrolling** and **App Blocker with Daily Limits**. The Home Screen icon still says Daywell. The five [screenshots](1.1.4/screenshots/contact-sheet.png) appear in order for both medium and large Dynamic Island displays. They use illustrative data. The [reviewer notes](1.1.4/app-review-notes.md) include first-install and existing-user steps.

At 22:16 UTC on December 20, a fresh read of App Store Connect confirmed the revised promotional text, description and What’s New. All three explain that people set their own time for one app or several. Apple still showed **1.1.4 Waiting for Review** with build 12. The second submitted screenshot and the first screen in build 12 show a 30-minute example with two apps. The review was left in place.

[Support versions 7 through 9](evidence/release-1.1.4-support-deployment.json) changed only the support HTML. The [public link](https://daywell-support.melnikovglebdm.chatgpt.site/support) is the direct support URL in the submitted listing. Both original support and privacy links still resolve. The privacy policy text is unchanged. The guide now covers custom minutes, a single app and a shared limit across three apps.

The [upgrade checks](../docs/VALIDATION.md) found one wording issue after submission. If access is off and a removal is queued, the pending card can still describe saved items as protected. The access warning at the top is correct. The live support page explains that blocking is unavailable in this state.

## After review

Apple released this version on December 22, 2026 at 19:40 UTC. The [Reddit plan](reddit-1.1.4.md) remains a draft. No posts or comments were sent. Check the [physical-device checklist](../docs/DEVICE_VALIDATION.md) separately from the simulator results.
