# Daywell 1.1.4 · English (US)

[App Store Connect](https://appstoreconnect.apple.com/apps/6820666833/distribution/ios/version/inflight) · [App Review notes](app-review-notes.md) · [Screenshot preview](screenshots/contact-sheet.png)

## Name

Daywell: Stop Scrolling

## Subtitle

App Blocker with Daily Limits

## Promotional text

You opened an app to reply to a friend. Twenty minutes later, you’re still scrolling. Set your own daily limit for one app or several, or block them at bedtime.

## Keywords

screen time,website,schedule,focus,social media,study,bedtime,doomscrolling,digital detox,control

## Description

Choose one app or several and decide how much time you want to spend on them each day. You can include websites and whole categories too.

Only time in your selection counts. If you pick several apps, they share one daily limit. Switch from one to another with five minutes left and you still have five minutes.

When time runs out, Daywell blocks everything you picked until the daily reset. There’s no skip button.

Want to stay off your phone at bedtime? Choose the hours you want those apps blocked. You can use a schedule on its own or combine it with your daily limit.

Getting started

• Pick a preset or type your own number of minutes. You can also schedule up to seven blocks a day.
• Give Daywell Screen Time access. Expand a category in Apple’s picker to choose individual apps or websites.
• Review your choices before you turn on blocking. Earlier use today may count.

The dashboard shows your next block and how much time you’ve spent on your selection. You can also compare today’s total iPhone screen time with your average over the previous seven days.

Changing your rules

You can lower a limit or add an app right away. Raising or removing a limit takes effect at the next daily reset. Removing an app or shortening a block waits until the reset and the end of any block that spans it. Check Upcoming changes to see the exact time or cancel a pending edit.

Privacy

Daywell is free and open source. There are no accounts, subscriptions, in-app purchases, ads or trackers. Your rules stay on your iPhone. If something goes wrong, you choose whether to share a diagnostic report.

Requires iOS 17.4 or later and Screen Time access. iOS can delay usage reports and blocking. You can turn off access in Settings or uninstall Daywell.

## What’s New

New to Daywell? Walk through an example, then set your own daily limit for one app or several. You can also use a schedule on its own. Review your choices before blocking starts.

The dashboard now shows when your next block starts or ends. When you edit a rule, you can see when the change will take effect.

We fixed a bug that could postpone an overnight change by a day if you saved it again after midnight. We also fixed reset times and weekly comparisons in time zones that skip midnight.

## Screenshots

Upload the five numbered PNGs from each display folder in order. The contact sheet is a preview only.

| Position | User question | Screen |
| --- | --- | --- |
| 01 | Can I stop scrolling at bedtime? | Dark dashboard with the next block at 21:00 |
| 02 | Does switching apps start a new timer? | First-run example with 20 minutes used and 10 left |
| 03 | What can I block? | Selection editor with three sample categories |
| 04 | How much time have I spent? | Selected activity and total iPhone screen time with a seven-day comparison |
| 05 | Do I need an account? | Rules and the Screen Time disclosure |

The [medium](screenshots/6.3-inch/) and [large](screenshots/6.9-inch/) sets are 1206 × 2622 and 1320 × 2868. The preview target uses the app’s SwiftUI views with sample data. No personal activity is depicted. The [original UX walkthrough](ux-review.md) records the starting point and measurement plan.

To reproduce the submitted layout, use the [1.1.4 branch](https://github.com/watchmesink/daywell/tree/codex/release-1.1.4) on a Mac with Xcode, XcodeGen and an iPhone 17 Pro simulator at 1206 × 2622. The script on the follow-up branch builds the [next update](next-update/README.md) in a separate folder.

```sh
DEVICE="<dedicated simulator UDID>" bash scripts/make-store-captures.sh
swift scripts/make-store-screenshots.swift
```

## Other details

The Home Screen name remains Daywell. The category is Productivity. The version links directly to the updated [support page](https://daywell-support.melnikovglebdm.chatgpt.site/support). The existing [privacy policy URL](https://daywell-support.tunedtoast2.chatgpt.site/privacy.html) redirects to the unchanged privacy page. Apple’s Asset Library names the new files with a `114-` prefix to distinguish them from the earlier draft.
