# Physical-device validation

A simulator build and core tests cannot verify Apple's authorization, callback delivery, shields, or usage measurements. Record the device model, iOS version, signing method, times, and observed delays for each check below. Use a test app or deliberately short temporary settings before enabling your intended routine.

## Setup

1. Install a development-signed build with all extensions and entitlements.
2. On a fresh install, check that the scrolling example leads to **Set my rules**. Enter a two-minute limit to speed up the test and add a block of at least 15 minutes that starts shortly in the future. Verify this creates no selection. On an existing install with a saved selection, verify the dashboard opens instead.
3. Tap **Continue**, grant Screen Time access and tap **Choose apps & websites**. Review the selection and rules before pressing **Activate protection**. Use one expendable test app. On separate runs try three apps, one category and one website. Avoid selecting apps needed for everyday use.
4. Record whether Screen Time “Share Across Devices” is enabled. Keep it off for an isolated-device timing check.
5. Note any selected activity earlier today: it counts toward the shared threshold. Do not infer a timing bug just because earlier use exhausts the two-minute allowance immediately.

## Acceptance checks

| Check | Expected result | Result / observed delay |
| --- | --- | --- |
| Cancel and resume | Cancelling Apple's picker leaves the app unprotected. Returning to the rules and continuing preserves choices until confirmation. Closing the authorization request shows how to retry | Pending |
| Custom minutes and a single app or website | The number you type appears at review and on the dashboard. Only the chosen item counts and the limit is labelled “Daily limit” | Pending |
| Three apps on one limit | Review and the dashboard show “Shared daily limit”. Switching between the selected apps uses the remaining time. Opening an unselected app does not reduce that time | Pending |
| Overlap a block and an exhausted limit | The dashboard explains both. Ending one restriction leaves the other in force | Pending |
| Reopen an unchanged pending edit during an overnight block | Saving again after midnight keeps its original effective time | Pending |
| Grant / deny permission | Denial shows a recoverable access state; approval permits activation | Pending |
| Start scheduled window with App Blocker closed | Selected apps, sites, and apps/sites in selected categories receive blocking shields | Pending |
| Category-only / website-only selection | Activation succeeds, rules and usage monitors apply, and choices survive reopening | Pending |
| Category website shield | Websites within a selected category receive the custom Close-only shield | Pending |
| Existing installation update | Old app selections, exhausted allowance, and queued changes survive the schema upgrade | Pending |
| Shield buttons in light/dark mode | Native button colors and label; closes the blocked app, with no bypass or extra-time control | Pending |
| Edit during a scheduled block | All editors open and save. Lower allowances, added apps, and more blocked time apply immediately; weaker edits appear under Upcoming changes and retain current protection | Pending |
| End scheduled window with allowance left | Selected activity becomes usable; daily usage is retained | Pending |
| Split usage across apps, categories, websites, and sessions | Combined usage reaches one shared daily threshold | Pending |
| Exhaust daily allowance | Every selected target is shielded until budget reset, including after a scheduled block ends | Pending |
| Share a problem while blocked or with access disabled | Share problem opens; the JSON attachment includes recent callbacks, registration times, rule state, system settings, and versions. Sharing leaves protection unchanged and excludes selection tokens and selected app/website identities from automatic logs | Pending |
| Increase/remove allowance | Today remains unchanged; pending value or removal applies at reset. Unconfigured rules are omitted from the combined card | Pending |
| Add/remove an app, category, or website | Additions apply immediately, including during blocks, without resetting exhaustion; removals remain queued until the displayed deadline tomorrow after any occurrence spanning midnight ends. Mixed replacements add now and remove later. Active and upcoming selections are displayed separately | Pending |
| Shorten, move, or remove schedule | Current windows remain; target windows and date appear under Upcoming changes, survive reopening, and activate at the saved deadline | Pending |
| Cancel pending changes | Pending allowance, selections, and schedules clear; immediate additions and stricter rules remain | Pending |
| Overlapping windows | End of the first window does not unblock while another remains active | Pending |
| Overnight / midnight | Schedule persists across reset; only the exhausted budget layer resets | Pending |
| Force-quit App Blocker | Scheduled and usage callbacks continue to enforce restrictions | Pending |
| Reboot, then first unlock | Persisted rules and allowance remain; monitor callbacks recover | Pending |
| Keep dashboard open across a boundary with delayed callbacks | The foreground refresh reconciles schedule/reset protection within its 15-second polling cadence; today's report advances to the new day | Pending |
| Travel with an exhausted allowance | Dashboard and native shield show the saved reset in the current local time; midnight is promised only when it is the actual next local midnight | Pending |
| Offline / airplane mode | Rules continue to run locally | Pending |
| Revoke / restore Screen Time access | App reports lost access; restoration reapplies saved restrictions | Pending |
| Uninstall | iOS removes the app's protection; this is an accepted escape route | Pending |
| Time-zone / DST transition | Local schedules reconcile; existing budget is not reset just by reopening | Pending |
| Screen Time report | Selected activity is prominent, total screen time is smaller, and both match current-device Screen Time; data stays inside the extension | Pending |
| Usage comparison | Total screen time versus the previous seven complete days; decreases green, increases red; no selected-activity comparison | Pending |
| Dashboard scrolling | Swipes beginning over either usage report scroll normally, and position stays stable through periodic refreshes; no dashboard icon row | Pending |

After the short checks, choose your intended daily blocks (optional) and allowance using the editors at any time. Fresh installations have no prefilled daily blocks and start with a 30-minute allowance. Raising a test allowance to 30 minutes is intentionally queued until the next day. Record a complete normal day, including midnight, before treating the build as verified for daily use.

If callbacks are delayed or missing, capture device logs under the `Daywell` subsystem, the configured intervals, and the OS version. Do not mark a test passed using simulated callbacks or the rule-test driver.
