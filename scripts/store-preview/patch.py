#!/usr/bin/env python3
"""Adapt copies of the app views for the simulator screenshot fixture.

make-store-captures.sh copies production Swift into a throwaway directory and
runs this script on that directory. The edits point those copies at Fixture.swift:
the simulator banner is dropped, selection and status use sample values, and
TodayUsageView is copied in so the preview can render it without the report
extension.
"""
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
ACTIVITY_REPORT = REPO_ROOT / 'Extensions/ActivityReport/ActivityReportExtension.swift'

# The leading newline is part of the match, so the next line keeps its indent.
# Only the first block is removed.
SIMULATOR_BANNER = re.compile(
    r'\n[ \t]*#if targetEnvironment\(simulator\)\n.*?#endif',
    re.DOTALL,
)
USAGE_SCOPE = re.compile(r'private enum UsageScope \{.*?\}', re.DOTALL)

CONTENT_VIEW = 'ContentView.swift'
EDITORS = 'Editors.swift'
REPORT_PREVIEW = 'ReportPreview.swift'

# Later snippets see earlier replacements. The status line's trailing
# "at: context.date)" is rewritten only after the decision call, which also
# contains "at: context.date", has already been replaced.
CONTENT_VIEW_SNIPPETS = [
    ('Text(selection.summary)', 'Text(MockSelection.summary)'),
    # A simulator selection has no real Screen Time tokens. Show the same report
    # views using explicit fixture values, preserving their layout and modifiers.
    ('if model.authorized, let selection = model.selection, !selection.isEmpty {',
     'if model.authorized, let selection = model.selection {'),
    ('model.snapshot.decision(at: context.date, calendar: .autoupdatingCurrent)',
     'model.snapshot.decision(at: MockUsage.now, calendar: .autoupdatingCurrent)'),
    ('at: context.date)', 'at: MockUsage.now)'),
    ("""        let calendar = Calendar.autoupdatingCurrent
        let today = usageDay
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        let interval = DateInterval(
            start: calendar.date(byAdding: .day, value: -7, to: today)!,
            end: tomorrow)

        return VStack""", '        VStack'),
    ("""DeviceActivityReport(.daywellToday, filter: DeviceActivityFilter(
                segment: .daily(during: DateInterval(start: today, end: tomorrow)),
                applications: selection.applicationTokens, categories: selection.categoryTokens,
                webDomains: selection.webDomainTokens))""",
     'TodayUsageView(summary: MockUsage.selected, scope: .selected)'),
    ("""DeviceActivityReport(.daywellTotalToday, filter: DeviceActivityFilter(
                segment: .daily(during: interval)))""",
     'TodayUsageView(summary: MockUsage.total, scope: .total)'),
]

EDITOR_SNIPPETS = [
    ('''                    if selection.isEmpty {
                        Text("Nothing selected").foregroundStyle(.secondary)
                    } else {
                        SelectionRows(selection: selection)
                    }''', '                    MockSelection.rows'),
    ('Text(selection.summary)', 'Text(MockSelection.summary)'),
    ('.disabled(model.working || selection.isEmpty)', '.disabled(model.working)'),
]


def replace_snippets(text, filename, snippets):
    """Replace each snippet in order, or stop if one is missing."""
    for old, new in snippets:
        assert old in text, f'{filename}: {old!r} not found'
        text = text.replace(old, new)
    return text


def drop_simulator_banner(text):
    """Drop the simulator banner; the fixture stands in for an authorized iPhone."""
    return SIMULATOR_BANNER.sub('', text, count=1)


def report_preview(report):
    """Reuse TodayUsageView without the extension entry point or the live query.

    The fixture only widens `private` to the module default so the preview
    target can compile the production rendering code.
    """
    scope = USAGE_SCOPE.search(report)
    assert scope, 'UsageScope declaration not found'
    view = report[report.index('private struct TodayUsageView:'):]
    visible_scope = scope.group().replace('private enum', 'enum', 1)
    visible_view = view.replace('private struct TodayUsageView:', 'struct TodayUsageView:', 1)
    return 'import BlockingCore\nimport SwiftUI\n\n' + visible_scope + '\n\n' + visible_view


def rewrite(directory, filename, snippets):
    path = directory / filename
    path.write_text(replace_snippets(path.read_text(), filename, snippets))


def adapt(source_dir, report_path=ACTIVITY_REPORT):
    """Rewrite a copied app source directory for the store-preview target."""
    source_dir = Path(source_dir)
    report_path = Path(report_path)
    content_view = source_dir / CONTENT_VIEW
    content_view.write_text(drop_simulator_banner(content_view.read_text()))
    rewrite(source_dir, CONTENT_VIEW, CONTENT_VIEW_SNIPPETS)
    (source_dir / REPORT_PREVIEW).write_text(report_preview(report_path.read_text()))
    rewrite(source_dir, EDITORS, EDITOR_SNIPPETS)


def main(argv):
    adapt(argv[1])


if __name__ == '__main__':
    main(sys.argv)
