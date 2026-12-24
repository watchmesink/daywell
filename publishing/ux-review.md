# Daywell usability review

This walkthrough of 1.1.3 predates implementation. The recommendations below reflect the interface and store previews without session analytics or a user study. See the [1.1.4 release record](release-1.1.4.md) for what shipped in the build and the [submitted listing](1.1.4/app-store-listing.md) for the final title and copy.

## 1. Make the first commitment clear

**Where** — Onboarding and the selection editor in `App/ContentView.swift` and `App/Editors.swift`.

The first screen leads with “A little more room in your day.” The 30-minute default sits below the permission button. A person can choose apps without seeing how much time they share or realizing that the limit cannot be raised immediately.

Lead with “One daily limit for the apps you choose.” Before the system prompt, explain “Daywell uses Screen Time to apply your rules. You’ll choose what to block next.” Keep Apple’s neutral **Continue** label. Show the existing editable rule above the final action. For the default setup, say “30 minutes a day across everything you select. Time used earlier today may count.”

Both the toolbar and bottom button currently save the same selection. Use **Activate protection** consistently on first setup. When all rules have been removed, say **Save selection** and “Nothing will be blocked until you add a rule.” Change neither the default nor the authorization flow.

**Check** — Before committing, a new user can tell whether two chosen apps share 30 minutes, what counts today and whether anything will be blocked.

## 2. Make the dashboard answer “Can I use it now?”

**Where** — `statusSummary` and `appCard` in `App/ContentView.swift`, plus `TodayUsageView` in the activity report extension.

“TIME AVAILABLE” and “Blocked activity” appear together. The largest text is motivational while the next block and actual usage are small. Rename the card **Your selection**. Use the existing status and transition time for the primary line.

- When available, show **Next block at 21:00** above **18 min used today**. For an allowance-only routine, lead with **Daily limit active**.
- During a scheduled block, show **Scheduled block ends at 08:00**. When the daily limit is also exhausted, show the reset separately. A schedule ending does not guarantee access.
- When permission is missing, show the existing recovery action once and suppress the competing schedule summary.
- Keep the device-wide number visually secondary and label it **Total iPhone screen time**. Preserve “Waiting for Screen Time” for missing data. Avoid showing a live countdown from a delayed usage report.

**Check** — A person can identify the current restriction, the next transition and which time counts toward the limit without scrolling. Check VoiceOver order and large text on a small iPhone.

## 3. Explain delayed edits where they happen

**Where** — `LimitEditor`, `ScheduleEditor`, `ApplicationEditor` and the dashboard’s `pendingCard`.

The limit editor lists multiple timing rules, and the dashboard can show the old value while the editor opens with tomorrow’s value. Use the same rule decision and effective date already used by the app. Place a short explanation directly under the affected field.

- For an increase, show **30 min today · 45 min from tomorrow at 00:00**, using the real local reset time.
- For a reduction, show **Takes effect now. Time used today still counts.**
- For a mixed selection edit, show **Additions apply now. Removals start tomorrow at 08:00.** Use the actual overnight end time.

Keep **Upcoming changes** and its existing cancellation action. Move pending values alongside the matching rule and make the scope of **Cancel all pending changes** explicit. Use the same term, **daily limit**, throughout the main flow.

**Check** — After saving an increase, reopening the editor or crossing midnight during an overnight block, the active and queued values remain distinguishable.

## 4. Make small edits easier

**Where** — The rules card and editors.

Make each existing Edit or Change row tappable across its width. Give repeated controls specific VoiceOver names such as “Edit daily blocks” and “Edit daily limit.” Show the existing 15-minute minimum next to an invalid time range and the 1–1,440 minute range beside an invalid daily limit. Keep the correction near the input when the keyboard is open. Separate removal actions from routine edits.

**Check** — Test entries of 0, 1, 1,440 and 1,441 minutes, a 14-minute block and an overnight block. Validity and timing must still come from the existing policy.

## Discovery and measurement

The [US product page](https://apps.apple.com/us/app/id6820666833) for 1.1.3 used “Screen Time Control - Daywell” and “Screen time, simple & private.” Both spent space on the same phrase. **App Blocker by Daywell** puts the action first and retains continuity with the installed name. **Screen Time Limits & Schedules** covers the category and both ways to set a rule. The keyword field keeps “control” and adds specific use cases. This is a positioning hypothesis. No keyword volume or ranking lift was assumed.

[Apple’s search guidance](https://developer.apple.com/app-store/search/) explains the searchable fields. [Apple’s product page guidance](https://developer.apple.com/app-store/product-page/) explains why the first three screenshots carry the main use cases. The new sequence leads with a real situation, explains the shared limit, then shows the scope of blocking. The existing [German storefront review](https://apps.apple.com/de/app/id6820666833) mentions simplicity and the lack of registration or subscription. That is one useful signal, with too little evidence to infer broad demand.

Compare two equal 14-day periods around release in App Store Connect, excluding the release day and allowing the listing to propagate. Use complete weeks on each side under a consistent storefront and acquisition filter. Extend the windows if traffic is low.

- Filter to **App Store Search**. Compare unique impressions and first-time downloads. Record Apple Ads activity separately before interpreting search as organic.
- Calculate first-time downloads per 1,000 unique search impressions. This custom measure excludes redownloads from the numerator. Check the absolute numbers alongside the rate.
- Check day-seven retention when a comparable cohort is available. App opens are an imperfect proxy for a blocker that works in the background. Test setup comprehension directly with the checks above.

A combined listing update cannot isolate the effect of the name. If first-time downloads stall despite more impressions, test the bedtime and shared-limit screenshots in first position with identical metadata.
