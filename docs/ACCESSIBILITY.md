# Screen Time access and large text

This follow-up was tested after the [1.1.4 (12) submission](https://github.com/watchmesink/daywell/blob/codex/release-1.1.4/publishing/release-1.1.4.md). Build 12 contains the original interface shown in the left column. Both columns use iOS 27.3 and the largest accessibility text size on an iPhone SE (3rd generation) simulator. The schedule uses illustrative data. The editor runs in the Release app.

| Build 12 | Follow-up |
| --- | --- |
| <img src="assets/accessibility/build-12-schedule.png" width="270" alt="The clock splits digits across several lines next to Edit"> | <img src="assets/accessibility/follow-up-schedule.png" width="270" alt="06:00 to 08:00 and 21:00 to 00:00 with Edit below"> |
| <img src="assets/accessibility/build-12-limit.png" width="270" alt="Truncated title reading Shared daily…"> | <img src="assets/accessibility/follow-up-limit.png" width="270" alt="The full title reads Daily limit"> |

## What changed

- Large text puts **Edit** and **Change** below their summaries. Start and end times each get a line. The total screen time and comparison stack, and the shorter **Daily limit** title fits the editor.
- The example pairs labels with their times and stacks them at accessibility sizes. On short screens, the opening artwork uses less space so **Set my rules** stays visible at the standard text size. Captions, destructive actions and usage comparisons use stronger contrast in both appearances.
- The pending selection message describes whether Screen Time is off or no rules are set. With access restored and a rule in place it explains what remains in effect. The saved rules, deadlines and enforcement code are unchanged.

## Functional results

The Release simulator build and unsigned iPhone build both compiled, including the four extensions. All 15 functional UI cases passed on each of the SE and 17 Pro. They verify the first button fits on screen, labels and times stay paired in the accessibility tree, and the saved limit and pending selection survive restoring access. The [custom limit checks](VALIDATION.md) cover 17 minutes for one app and 25 minutes for three. All three upgrade checks also passed on a separate iPhone 16 simulator. No physical phone was available.

## Accessibility audit

Xcode 27.3 ran its full accessibility audit on ten screens or scroll positions per simulator. The first five cover the example, rules, limit editor, block editor and permission explanation. Five more cover app selection, review, activation and both ends of the dashboard using a simulator fixture. Each issue was recorded in the Xcode test results. A single control can produce several findings across screens.

| Audit observation | SE dark, build 12 | SE dark, follow-up | 17 Pro light, build 12 | 17 Pro light, follow-up |
| --- | ---: | ---: | ---: | ---: |
| Contrast, including near misses | 7 | 4 | 49 | 9 |
| Dynamic Type support | 15 | 11 | 16 | 12 |
| Possible clipping | 14 | 3 | 12 | 4 |
| Possible inaccessible text | 1 | 0 | 1 | 0 |
| **Total observations** | **37** | **18** | **78** | **25** |

**The automatic audits still fail.** On each device, four contrast observations point to the native Cancel and Save controls in the two editors. Xcode also flagged form text, toolbar labels and the dashboard status heading for Dynamic Type or possible clipping. It reported no hit-region or insufficient-description issues. The separate maximum-size walkthroughs passed on both models. The screenshots show the limit title, minutes, actions and schedule times. A manual VoiceOver check on a physical iPhone is still needed, especially for Apple's picker and remote Screen Time labels.

### Checking the five extra contrast findings on the 17 Pro

The scrolled dashboard produced the same five warnings in the full audit and two targeted repeats. In the last repeat, the footer frame stayed fixed across two measurements 200 ms apart before the audit. Each run produced the same foreground and background colors in Xcode's element screenshots.

| Label | Text and background sampled as sRGB | Contrast |
| --- | --- | ---: |
| +25% | `#AD2419` on `#F2F2F7` | 6.18:1 |
| Your selection | `#474747` on white | 9.29:1 |
| Change and Add daily blocks | `#3647AB` on white | 7.94:1 |
| 3 categories | Black on white | 21:1 |

These ratios compare the darkest color present in at least ten pixels with the most common background color in each crop. This spot check samples solid text pixels and misses lighter edges. All five Xcode findings remain in the table above. The two targeted repeats are excluded from the totals.

## Reproduce

Use a dedicated, booted simulator named `Daywell …` with XcodeGen available. Run the functional suite and the [audit](../Tests/DaywellUITests/AccessibilityTests.swift) separately. The audit returns a failure for every reported issue. Keep the result bundle to review Xcode's marked elements and the full-screen captures.

```sh
export DEVICE="<dedicated Daywell simulator UDID>"
bash scripts/test-ui.sh
bash scripts/test-ui.sh SWIFT_ACTIVE_COMPILATION_CONDITIONS=DAYWELL_ACCESSIBILITY_AUDIT \
  -only-testing:DaywellUITests/AccessibilityTests \
  -resultBundlePath "build/accessibility-$(date +%s).xcresult"
```

For the independent [upgrade checks](../Tests/UpgradeUITests/UpgradeChecks.swift) use another fresh simulator. The last case loads a 1.1.3 example with placeholder bytes for Apple tokens and checks that all three pending edits survive with access off. It verifies the original draft after restoring it.
