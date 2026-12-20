# Daywell · Next update

Draft for English (US). The [1.1.4 submission](../release-1.1.4.md), its [updated text](../app-store-listing.md) and its [images](../screenshots/contact-sheet.png) are preserved separately. Keep the existing name, subtitle, promotional text, keywords and description. The new What’s New and screenshots below are for the next update.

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

The first screen now explains how to set your own limit for one app or several. You can also skip the daily limit and block apps on a schedule.

We fixed a message that could make apps look protected after you turned off Screen Time access. We also made the limit editor and schedule easier to read at larger text sizes.

## Screenshots

The second screenshot now leads with “One app or several.” The setup example uses 30 minutes. The dashboard shows a custom 45-minute limit. Use the numbered images for the [6.3-inch](screenshots/6.3-inch/) and [6.9-inch](screenshots/6.9-inch/) sets. The [contact sheet](screenshots/contact-sheet.png) is for review only.

To regenerate the images, run the two commands below from the repository root with a dedicated iPhone 17 Pro simulator. They target this directory and leave the 1.1.4 submission untouched.

```sh
DEVICE="<dedicated simulator UDID>" bash scripts/make-store-captures.sh
swift scripts/make-store-screenshots.swift
```
