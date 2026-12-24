# Stop Scrolling: App Blocker 1.1.5 (13)

[Apple review receipt](https://appstoreconnect.apple.com/apps/6820666833/distribution/reviewsubmissions/details/42adf970-6b33-4142-97bb-ca0547dae68e) · [Submitted copy](app-store-listing.md) · [Screenshot gallery](screenshots/contact-sheet.png) · [Submission record](evidence/release-1.1.5-submission.json) · [Test results](../docs/VALIDATION.md)

Apple received one item, iOS 1.1.5 (13), on December 24, 2026 at 13:55 UTC (14:55 Berlin). The receipt showed **Waiting for Review**. The update is set to release automatically to all users on approval and keep the existing rating. The [US storefront](https://apps.apple.com/us/app/id6820666833) still served 1.1.4 at 13:56 UTC.

## What people will see

| Surface | Change |
| --- | --- |
| App Store name | **Stop Scrolling: App Blocker** pairs the problem with the tool in 27 characters. |
| Subtitle | **Screen Time Limits & Schedules** uses all 30 characters for the two ways to block distractions. |
| Description and screenshots | A bedtime block repeats nightly. A single daily limit can cover several apps. Switching apps leaves the remaining time unchanged. |
| iPhone | **App Blocker** appears under the existing sunset icon, at launch and in Settings. Existing rules carry over. |

The [keyword field](app-store-listing.md#keywords) uses 99 bytes for related searches, including doomscrolling, social media, bedtime, study and digital detox. The description starts with spending less time on the phone and explains why daily check-ins are unnecessary. The [release notes](app-store-listing.md#whats-new) help returning users recognize the icon and find their saved rules.

This update also includes the changes to custom minutes, single and shared limits, larger text and the message shown when Screen Time access is off. The blocking logic, bundle IDs, App Group, monitor names and saved document format are unchanged. The original project and scheme names remain available to existing build scripts.

## Distribution checks

The [implementation](https://github.com/watchmesink/daywell/commit/c1c68b2acb81add82b2944d1895dba0f511a832c) builds for iPhone on iOS 17.4 or later. The [local export audit](evidence/release-1.1.5-build13-audit.json) checked the app and four extensions. Xcode warned about the intermediate ExtensionKit path. The exported app contains the report in `Extensions/ActivityReport.appex`.

Xcode uploaded from the same signed archive with build-number management disabled. It reported success at 11:25:26 UTC. The audit checksum identifies the separately exported local IPA. App Store Connect processed build 13 and showed it on the review receipt.

After saving, the English (US) name, subtitle, promotional text, description, keywords, What’s New, [review notes](app-review-notes.md), support URL and copyright were read back in App Store Connect. Each display size showed only the five new screenshots in the intended order. The original images remain in the Asset Library. The [previous listing](1.1.4/app-store-listing.md) and its original files are archived together.

The [website](https://daywell-support.melnikovglebdm.chatgpt.site/) now shows the same name and setup instructions. The original support and privacy links still work for earlier installations. See the [deployment record](evidence/release-1.1.5-support-deployment.json).
