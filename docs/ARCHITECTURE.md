# Architecture

## Rule evaluation

`BlockingCore` is a Foundation-only Swift package. The containing app and the monitor extension use the same `ProtectionCoordinator`, `BlockingPolicy`, and `ProtectionSnapshot`. The core accepts edits during active schedules. Stronger protection applies immediately; weaker protection is persisted with an effective date, so editing cannot release today's restrictions.

Windows use local calendar dates, start inclusively and end exclusively. An end time before the start continues into the next day. Their union determines whether a scheduled block is active and the next real change in availability. A fully covered day has no misleading early-unlock timestamp.

Fresh installs start with no scheduled windows and a 30-minute shared allowance. Saved windows are decoded as stored, so an update preserves existing schedules. Daily windows and the daily allowance are independently optional. Increasing or removing an active allowance stores a pending change with an effective date; draft rules without any selected activity apply immediately. An absent allowance stays absent during reconciliation. Usage reports remain visible whenever access is authorized and activity is selected, including during blocks and without an allowance. Adding apps, categories, or websites applies immediately, including during scheduled blocks, and preserves an exhausted allowance, including threshold callbacks received during monitor replacement. For a mixed selection edit, the union of old and new tokens of every kind is protected immediately and the desired selection is queued. Removals and schedule edits that free any blocked minutes take effect at the next reset, extended to finish occurrences spanning that reset. The deadline is fixed when saving so continuous daily coverage cannot postpone changes indefinitely. Schedule strengthening compares the union of blocked minutes, including overlapping and overnight windows. Cancelling pending edits retains the existing rules. There is no early-unlock API, URL handler, debugging control, or shield override.

## iOS enforcement

The Family Controls picker returns opaque `ApplicationToken`, `ActivityCategoryToken`, and `WebDomainToken` values. `BlockingSelection` keeps their encoded data in separate normalized arrays. The picker supports entire categories, individual apps, and websites; any one kind can activate protection. The adapter uses `DeviceActivityCenter` to install:

- A recurring midnight monitor to advance pending edits and maintain future budget monitoring.
- One recurring monitor per daily blocking window.
- Dated, non-repeating usage monitors for the current and following budget day, each with one shared threshold across selected apps, categories, and websites.

The dated usage names contain a configuration generation and cycle UUID. Expired callbacks cannot consume a new day's allowance. Repeated callbacks are idempotent. `includesPastActivity: true` asks iOS to include earlier usage in the same calendar interval after activation or registration changes. Foreground wall-clock timers are not used to measure app use.

The next day's budget monitor is registered in advance. Its callbacks also advance state if the midnight callback arrives late. The recurring midnight monitor can recover the rolling pair after longer interruptions. All callback paths recompute the full decision instead of blindly unblocking on `intervalDidEnd`.

Two named `ManagedSettingsStore` instances independently apply the schedule and exhausted allowance. Each layer sets or clears explicit applications and web domains plus both application-category and web-domain-category policies. Entire categories cover both kinds of activity. Every token kind must decode successfully before replacing existing shields. At transitions, restrictive assignments are made before clearing inactive layers. The shield action extension always returns `.close`; its button uses the system's default label and colors.

The selected-activity report filters all three token kinds and sums today's application/site durations, counting each token once per segment without adding category totals. The separate total report uses unfiltered segment screen-on duration and compares today with the mean of the previous seven complete local-calendar days. Both report contexts default to the current device. Missing daily segments leave the total comparison unavailable; a zero baseline never produces an infinite percentage. Decreases are green and increases red. Usage remains inside the report extension and is not exported to the parent app or a server.

The dashboard shows selection counts and a Change action without a token-icon carousel. Read-only report hosts disable hit testing so dashboard swipes pass through them. The 15-second timeline updates only the status copy, and unchanged storage polls do not publish model updates. Report day boundaries refresh when the app becomes active or the system reports a significant time change.

## Persistence and update transactions

App Group storage uses a versioned Codable document, atomic file replacement, and a separate file lock for concurrent readers/writers. Files remain accessible after the first unlock following reboot. Unreadable or unknown-version state causes an error and leaves installed shields untouched.

Schema version 3 stores separate application, category, and web-domain arrays for active, staged, and pending selections. `pendingSelection` replaces the app-only pending field. Version 1 documents with a single app token and version 2 app arrays, including their queued changes, are read and upgraded on the next write. Versions 1 and 2 retain their existing apps, exhausted cycles, and deadlines. Optional `pendingWindows` stores a queued schedule and its effective date; documents without this field still decode. The App Group file path is unchanged so an installed build keeps its saved protection.

The app appears as App Blocker on iPhone. The Xcode project and scheme remain Daywell. Bundle IDs, the App Group ID, monitor names, and named settings stores retain their original `InstaBlock` / `instablock` identifiers so an installed build can update in place and keep its saved protection. The App Group lookup key and Device Activity report contexts are also unchanged.

A second, nonblocking operation lock serializes monitor changes. API registration happens outside the state-file lock so a synchronously delivered callback can persist its result without deadlocking. Callbacks do not wait for the operation lock.

A new configuration is staged on disk, all of its monitors register, then it becomes active. Thresholds received while staged are retained; compatible threshold events from the previous generation are merged. If registration fails or a staged update is interrupted, compatible threshold evidence is merged back into the retained active configuration before the staged snapshot is discarded. Evidence transfers only between identical budget cycles when the receiving policy includes every source target and has an equal or smaller allowance. A failed addition or stricter draft cannot incorrectly exhaust the previous policy.

Old monitors are retired after successful commit. Recovery also removes obsolete owned registrations before another replacement begins, including generations left behind by a crash after commit. Active and unrelated monitors remain registered, and a failed replacement still retains the active policy. This keeps the rolling daily replacement within the activity limit instead of repeatedly failing behind stale generations.

Seven windows leave room for two complete configurations during replacement: each has at most seven window monitors, two budget monitors, and one midnight monitor. Platform registration failures are still handled explicitly.

The 15-second foreground refresh reconciles protection as well as reading state, providing a fallback for missed schedule/reset callbacks. Unchanged plans do not re-register monitors, and unchanged documents are not published into the dashboard. Report day boundaries also refresh when reconciliation rotates the current cycle. Full reconciliation additionally runs on foregrounding and significant time changes. A save awaits any in-flight app refresh; a revision check prevents stale refresh results from replacing the saved UI state.

## Local diagnostics and problem sharing

The app, monitor, and shield extensions keep a best-effort event journal in the App Group's separate `Diagnostics` directory. Four JSON-lines files rotate at 128 KiB each. A nonblocking advisory lock prevents concurrent writers from interleaving records; callbacks never wait for another diagnostic writer. Interrupted records are isolated and counted when reading. Logging errors never throw into rule enforcement, and diagnostic data is not part of the protection document/schema.

Events capture registration requests/results, callback types and acceptance/rejection, configuration commits/rollbacks, changed state/shield settings, shield presentation/actions, authorization, app lifecycle, time changes, and error domains/codes. Wall-clock timestamps and monotonic uptime help identify an immediately delivered threshold or a clock change. Sanitized snapshots include rules, counts, cycle IDs, deadlines, and pending changes; they omit raw tokens and selected app/website identities.

**Share problem** is available in setup and the dashboard, including when authorization or state loading fails. It opens a form for the problem's description, time, and optional displayed usage, then the native share sheet with a JSON attachment. Collection reads persisted state and actual registered monitors/shield settings without reconciliation or any rule changes. Partial collection failures appear in the report. Nothing is uploaded automatically. Exported files remain temporarily available for share extensions and are pruned on subsequent exports.

The form prominently displays device uptime before sharing. Every app/extension bundle includes `PrivacyInfo.xcprivacy`, declaring the optional-bug-report uptime reason `3D61.1` and the own-container file-metadata reason `C617.1`. Uptime is shared only after the user chooses to share the specific report, for investigating or responding to that problem. These declarations follow Apple's [required-reason API definitions](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitype).

Usage measurements remain inside Apple's report extension; the optional usage field is explicitly entered by the user. Logs begin with an instrumented build and cannot reconstruct earlier incidents. See [the protection audit](PROTECTION_AUDIT.md) for discovered defects, their fixes and remaining limitations, diagnostic signatures, and the standalone verification harness.

## Time changes and platform limits

- Daily intervals use calendar midnights, including 23-hour and 25-hour daylight-saving days.
- Scheduled windows adopt the device's current time zone when state is reconciled. Launch, foregrounding, significant-time notifications, and extension callbacks trigger reconciliation.
- An existing budget keeps its original reset instant across a time-zone change. Once that boundary passes, a new local-calendar day is monitored with its earlier usage included. This can temporarily differ from local midnight; the stored reset instant is authoritative.
- Exhaustion messages in the dashboard and shield use that stored reset instant. They promise midnight only when it is the next midnight in the current calendar and time zone; otherwise they show the local reset date and time.
- Moving the clock backward does not erase an already-exhausted cycle. This is not protection against all system-time manipulation. Manual time changes, permission revocation, uninstalling, changing/rebuilding the source, and invalid signing are outside the in-app lock boundary.
- iOS can delay or miss callbacks. Device-level behavior must be measured on the intended OS version, especially after reboot and force-quit. If monitoring cannot be restored, the app reports the error and retains whatever restrictions are already installed; it cannot guarantee new blocks will start without OS callbacks.
- Rules are stored locally, without cloud synchronization. Apple's own Screen Time “Share Across Devices” setting may affect reported/counted activity.
- Website choices and enforcement use Apple's Screen Time domain tokens and depend on the supported browser and OS. Category membership is resolved by iOS. Validate explicit domains and websites inside categories on the intended device.
- Explicit shields are limited to 50 application tokens and 50 domain tokens. Selection validation also caps categories at 50. During a replacement, retained targets awaiting removal count toward these limits; an oversized union is rejected before changing protection.

## Research basis

This is an independent functional implementation of the requested core behavior. No AppBlock binary, proprietary source, branding, or subscription system is included. REA was evaluated during planning and was unnecessary for the public-API implementation.

- [AppBlock's iOS feature descriptions](https://appblock.app/ios/)
- [Apple's Screen Time overview](https://developer.apple.com/videos/play/wwdc2022/110336/)
- [Past activity accounting](https://developer.apple.com/documentation/deviceactivity/deviceactivityevent/includespastactivity)
- [Minimum monitoring interval](https://developer.apple.com/documentation/deviceactivity/deviceactivitycenter/monitoringerror/intervaltooshort)
