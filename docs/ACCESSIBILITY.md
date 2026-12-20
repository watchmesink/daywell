# Screen Time access and large text

This follow-up was tested after the [1.1.4 (12) submission](https://github.com/watchmesink/daywell/blob/codex/release-1.1.4/publishing/release-1.1.4.md). Build 12 contains the original interface shown in the left column. Both columns use iOS 27.3 and the largest accessibility text size on an iPhone SE (3rd generation) simulator. The schedule uses illustrative data. The editor runs in the Release app.

| Build 12 | Follow-up |
| --- | --- |
| <img src="assets/accessibility/build-12-schedule.png" width="270" alt="The clock splits digits across several lines next to Edit"> | <img src="assets/accessibility/follow-up-schedule.png" width="270" alt="06:00 to 08:00 and 21:00 to 00:00 with Edit below"> |
| <img src="assets/accessibility/build-12-limit.png" width="270" alt="Truncated title reading Shared daily…"> | <img src="assets/accessibility/follow-up-limit.png" width="270" alt="The full title reads Daily limit"> |

## What changed

- Large text puts **Edit** and **Change** below their summaries. Start and end times each get a line. The total screen time and comparison stack, and the shorter **Daily limit** title fits the editor.
- The example pairs each app label with its usage and stacks them at accessibility sizes. Captions, destructive actions and usage comparisons use stronger contrast in both appearances.
- The pending selection message describes whether Screen Time is off or no rules are set. With access restored and a rule in place it explains what remains in effect. The saved rules, deadlines and enforcement code are unchanged.

## Functional results

The Release simulator build and unsigned iPhone build both compiled, including the four extensions. All 14 functional UI cases passed on each of the SE and 17 Pro. They verify the paired names and time values in the accessibility tree, the saved limit and the pending selection after access returns. All three upgrade checks also passed on a separate iPhone 16 simulator. No physical phone was available.

## Accessibility audit

Xcode 27.3 ran its full accessibility audit on ten screens or scroll positions per simulator. The first five cover the example, rules, limit editor, block editor and permission explanation. Five more cover app selection, review, activation and both ends of the dashboard using a simulator fixture. Each issue was recorded in the Xcode test results. A single control can produce several findings across screens.

| Audit observation | SE dark, build 12 | SE dark, follow-up | 17 Pro light, build 12 | 17 Pro light, follow-up |
| --- | ---: | ---: | ---: | ---: |
| Contrast, including near misses | 7 | 4 | 49 | 4 |
| Dynamic Type support | 15 | 11 | 16 | 12 |
| Possible clipping | 14 | 3 | 12 | 4 |
| Possible inaccessible text | 1 | 1 | 1 | 1 |
| **Total observations** | **37** | **19** | **78** | **21** |

**The automatic audits still fail.** The four remaining contrast observations on each device point to native Cancel and Save toolbar controls in the two editors. The other flags include form rows, the status heading, and an unidentified region of the introduction. No hit-region or insufficient-description issues were reported. The separate maximum-size walkthroughs passed on both models. The screenshots show the limit title, minutes, actions and schedule times. A manual VoiceOver check on a physical iPhone remains useful, especially for Apple's picker and remote Screen Time labels.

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
