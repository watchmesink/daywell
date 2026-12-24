# Stop Scrolling: App Blocker · 1.1.5 · English (US)

[App Review receipt](https://appstoreconnect.apple.com/apps/6820666833/distribution/reviewsubmissions/details/42adf970-6b33-4142-97bb-ca0547dae68e) · [Review notes](app-review-notes.md) · [Screenshot preview](screenshots/contact-sheet.png) · [Previous listing](1.1.4/app-store-listing.md)

## Name

Stop Scrolling: App Blocker

## Subtitle

Screen Time Limits & Schedules

## Promotional text

You meant to check one message. Now it’s midnight. Pick the apps that keep you scrolling, set a bedtime block once, and let your iPhone repeat it every night.

## Keywords

doomscrolling,social media,focus,website,bedtime,study,phone,digital detox,distractions,usage,daily

## Description

Spend less time on your phone with a daily limit for the apps you scroll through most. Set it once and your iPhone applies it every day. You don’t need to open App Blocker each morning.

One limit, even when you switch apps

Pick one app or share a limit across several apps, websites or whole categories. Say you allow 30 minutes a day for social media. After 20 minutes in one app, you have 10 minutes left to use in any of them. Switching apps won’t restart the clock.

When time runs out, iOS blocks everything you picked until the next daily reset. There’s no skip button. Blocking covers the whole app, including messages.

Keep bedtime, mornings or study time clear

Choose when a block starts and ends, even if it runs overnight. Set up to seven blocks a day. Use a schedule on its own or combine it with a daily limit. A scheduled block still applies when you have minutes left.

Set up once

• Choose a preset or enter your own number of minutes.
• Allow Screen Time access, then pick apps and websites in Apple’s picker. Expand a category to choose individual apps.
• Review your choices and turn on protection. Earlier use today may count.

When you want to check in, see how much time you’ve spent on your selection and compare your total iPhone screen time with your seven-day average.

Changing your rules

Lower a limit or add an app right away. If you raise or remove an active limit, the change takes effect at the next daily reset. Removing an app or shortening a block also waits until then, or until an overnight block ends if it runs past the reset. Under Upcoming changes, you can see when each edit takes effect or cancel all pending changes.

Privacy

Your rules and activity stay on your iPhone. No account, subscription, in-app purchases, ads or trackers. The code is open source. You choose whether to share a problem report.

Requires iOS 17.4 or later and Screen Time access. iOS can delay reports and blocking. You can turn off access in Settings or uninstall the app.

## What’s New

Look for App Blocker on your Home Screen. The icon is the same, and your saved limits and schedules carry over. There’s no need to set them up again.

The first screen now shows how to choose your own limit for one app or several. We also made times easier to read at larger text sizes and fixed a message that could make apps look blocked when Screen Time access was off.

## Other fields

- Copyright — 2026 App Blocker contributors
- Support — https://daywell-support.melnikovglebdm.chatgpt.site/support
- Privacy policy — [original URL](https://daywell-support.tunedtoast2.chatgpt.site/privacy.html) redirects to the [current policy](https://daywell-support.melnikovglebdm.chatgpt.site/privacy).

The published URLs stay the same so people with older versions can still reach both pages.

## Screenshots

Upload the five numbered PNGs in each of the [1206 × 2622](screenshots/6.3-inch/) and [1320 × 2868](screenshots/6.9-inch/) sets. The contact sheet is for preview only. The first three show a nightly block, the daily limit across apps and the selection editor. The last two show usage and the Screen Time disclosure. Captures use the app’s SwiftUI views with sample activity.

Regenerate both sets on an iPhone 17 Pro simulator from the repository root.

```sh
DEVICE="<dedicated simulator UDID>" bash scripts/make-store-captures.sh
swift scripts/make-store-screenshots.swift
python3 -I scripts/check-store.py
```

## Listing decisions

The name pairs the problem with the tool people can look for. The subtitle spends all 30 characters on the two ways to reduce screen time. The 99-byte keyword field adds situations and related searches without repeating the name, subtitle or Productivity category. The opening copy explains that limits repeat without daily check-ins. The Home Screen and Settings use the shorter **App Blocker**.

Apple describes how [search relevance](https://developer.apple.com/app-store/search/) and [product page fields](https://developer.apple.com/app-store/product-page/) work. Compare unique App Store Search impressions, product page views and first-time downloads over two complete 14-day periods before and after the public release. Exclude release day and keep the storefront filter consistent. Check first-time downloads per 1,000 unique search impressions alongside the totals. Note holiday traffic, the December 22 update and any paid campaigns when interpreting the results. The changes to text and screenshots went out together, so a change in downloads cannot isolate the effect of the name. Daily launches matter less here because the rules run automatically.
