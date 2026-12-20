# Daywell 1.1.4 on Reddit

Drafts only. Start with [r/SideProject](https://www.reddit.com/r/SideProject/) once the [App Store listing](https://apps.apple.com/app/id6820666833) actually offers 1.1.4. The useful question is whether someone understands the shared limit and the wait for extra time before they turn it on.

## First post for r/SideProject

**Daywell - A daily limit for the iPhone apps you open without thinking**

I made Daywell for that thing where you open Instagram to reply to a friend, spend 20 minutes in Reels, close it and open TikTok without even putting your phone down.

You decide how much time to give yourself each day. Pick just Instagram, or include TikTok and Threads in the same limit. If you have five minutes left when you close Instagram, opening TikTok still leaves you five.

When time's up, iOS blocks whatever you picked. I left out the "five more minutes" button. You can raise your limit, but the extra time only kicks in at the next daily reset. You can still turn off Screen Time access in Settings.

In the new setup I explain that wait just before you turn blocking on. Would you want to see it earlier, when you're picking the limit?

It's free and open source. No account or subscription.

[App Store](https://apps.apple.com/app/id6820666833) · [Code for this release](https://github.com/watchmesink/daywell/tree/codex/release-1.1.4)

## Where and when

These are alternatives. Give each conversation time and skip communities where the developer account doesn't qualify. The timing below is a launch suggestion. The linked community rules take precedence.

| Community | Timing and fit | Checks before posting |
| --- | --- | --- |
| [r/SideProject](https://old.reddit.com/r/SideProject/) | Start here once 1.1.4 is live. Choose a time when you can reply for an hour. | Use the project name and a short description in the title. Ask for feedback on a specific interaction. Use the first draft as a text post. |
| [r/apple](https://www.reddit.com/r/apple/wiki/rules/) | An eligible Sunday at 18:00 UTC, comfortably inside Sunday in both US time zones mentioned by [the sidebar](https://www.reddit.com/r/apple/about/rules.json) and [recent moderator replies](https://www.reddit.com/r/apple/comments/1yjvyxn/removed/). | Developer text post with an App Store link. Use only if the account has at least five genuine unrelated r/apple contributions in the past month, spread over time, and self-promotion is at most 10% of activity. Skip if unsure. No surveys or repeated weekly promos. |
| [r/iOSProgramming](https://www.reddit.com/r/iOSProgramming/about/rules.json) | A later [Saturday in Pacific time](https://www.reddit.com/r/iOSProgramming/comments/1yogh24/removed/) with App Saturday flair. The date bug is a better fit than a product announcement. | Prior participation and the annual one-app-post allowance must be available. Follow the [App Saturday guide](https://www.reddit.com/r/iOSProgramming/wiki/app-saturday/). Check that the AI disclosure describes the whole project accurately before using it. |
| [r/iosapps](https://www.reddit.com/r/iosapps/comments/1xjj7fz/riosapps_moderation_update_phase_3_clearer_rules/) | Look for the current monthly App Shelf thread. Use a personally written comment there if the thread is open. | The moderators exclude AI-written posts. **Do not paste any draft from this file there.** Disclose that you are the developer. If no shelf is open, wait. |

The r/iosapps main feed has extra conditions for Screen Time apps. The [pinned update](https://www.reddit.com/r/iosapps/comments/1xjj7fz/riosapps_moderation_update_phase_3_clearer_rules/) supersedes older guidance. The [current moderation reminder](https://www.reddit.com/r/iosapps/comments/1ypc6om/removed/) confirms the baseline of 300 Reddit karma, a 90-day account and a 30-day app history. For an app blocker, check the additional requirement of 20 App Store ratings, an established GitHub account or 50 community karma, as well as the main-feed trust criteria and the 30-day posting interval. Daywell has been in the store since October 2026. Eligibility is otherwise unverified.

If eligible, write the r/iosapps post yourself. Cover the problem, a named comparison and pricing. Use Free flair, disclose authorship and include the direct App Store link. Useful facts for your own comparison are that [Apple Screen Time](https://support.apple.com/guide/iphone/set-schedules-with-screen-time-iphb0c7313c9/ios) already offers App Limits and Downtime. Daywell's specific choices are a close-only screen and a wait until the next reset to raise an active limit. Neither prevents the phone owner from changing Settings.

## Sunday option for r/apple

**I built Daywell, a free iPhone app blocker with no "five more minutes" button**

I built Daywell to make it a little harder to give myself another 15 minutes in the middle of a scroll.

I can set a limit for just one app or share it across a few. Say I give myself 25 minutes for Instagram, TikTok and Threads. If I spend 15 minutes on Reels, I have 10 left for whichever of the three I open next.

You choose the apps and the number of minutes. If you only care about staying off your phone at bedtime, you can skip the daily limit and set the hours you want those apps blocked.

The screen that comes up when you're out of time has one button. It closes the app. If I raise the limit in Daywell, the extra time starts at the next daily reset. I can still turn off Screen Time access in Settings.

The new setup walks through that with an example before you turn blocking on. It's open source, with no account, ads or in-app purchases. It runs on iPhones with iOS 17.4 or later.

[Daywell on the App Store](https://apps.apple.com/app/id6820666833)

## Saturday option for r/iOSProgramming

**A day that started at 01:00 broke my Screen Time app's daily reset**

I built Daywell in SwiftUI with Family Controls, Device Activity and Managed Settings. The app and four extensions share rules through an App Group. There's no backend. The scheduling code is in a Swift package, so I can test it with a calendar and a date.

One test uses November 4, 2018 in São Paulo. The clocks skipped midnight. Foundation returned 01:00 for the start of the day. Adding one calendar day to that gave me 01:00 on November 5, an hour into the next day's budget.

I changed the calculation to `calendar.dateInterval(of: .day, for: now)?.end`. The test checks that the first budget ends exactly when the next one starts. The same date also exposed a missing day in the seven-day comparison. I now normalize each previous date to its own start of day.

[Regression tests](https://github.com/watchmesink/daywell/blob/47ea0289e8d38ce8d0a3d51edaf09e84edbe9c5d/Tests/BlockingCoreTests/ReleaseRegressionTests.swift) · [Daywell on the App Store](https://apps.apple.com/app/id6820666833)

I used Codex to implement the 1.1.4 changes and write the regression tests. I'd put this update in the "mostly or fully AI-generated" category.

## Replies and follow-up

- If someone asks about blocking only Reels, be clear that Daywell blocks the selected app as a whole. It can't leave Instagram messages open while blocking the feed.
- If someone asks about the example in the screenshots, explain that the apps start unselected. Tap Edit to choose a preset or type your own time. There’s one shared limit for whatever you pick, including websites and categories.
- If someone was blocked right away, ask whether they used that app earlier in the day or were inside a scheduled block. iOS can count earlier activity and delay reports. Link to [support](https://daywell-support.melnikovglebdm.chatgpt.site/support). Keep diagnostic attachments and personal usage details out of public comments.
- After 48 hours, group replies by misunderstandings about the shared clock, when edits take effect and the permission step. Record the words people used. Compare App Store product page views and first-time downloads with the same weekdays before release. Version and listing changes are bundled together, so those numbers alone can't establish Reddit's effect.

Skip [r/nosurf](https://www.reddit.com/r/nosurf/about/rules.json), [r/digitalminimalism](https://www.reddit.com/r/digitalminimalism/about/rules.json) and [r/productivity](https://www.reddit.com/r/productivity/about/rules.json). Their rules exclude app promotion or solicitation. [r/iPhoneApps](https://www.reddit.com/r/IPhoneApps/comments/1uy20l2/an_update_on_selfpromotion/) discourages standalone promotions. [r/opensource](https://www.reddit.com/r/opensource/about/rules.json) excludes AI-generated contributions.

Community guidance checked December 20, 2026. Recheck the relevant rules at posting time.
