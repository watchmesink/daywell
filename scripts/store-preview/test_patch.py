"""Behavior tests for the store-preview source adapter."""
import hashlib
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import patch

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = Path(patch.__file__)

# SHA-256 of adapting the current App sources. Update these when that Swift
# changes and the preview edits are still the ones make-store-captures.sh needs.
EXPECTED_SHA256 = {
    'ContentView.swift': 'bba4c750b529b30a8c4ffd8672f8671cb883ce66d1411ef7b841fdb7743ae5b7',
    'Editors.swift': '870f3d03f654596adb4f386c75658c200fcb0b7b1615b19cec3d10ec27cd0b3f',
    'ReportPreview.swift': '35d0cd9c13b1e54b443ae08fccb06d14c541c981aa4409794bbdb9e1e2a32bbe',
}


def copy_app_sources(directory):
    directory.mkdir(parents=True, exist_ok=True)
    for name in (patch.CONTENT_VIEW, patch.EDITORS):
        shutil.copy(ROOT / 'App' / name, directory / name)


class ReplaceSnippetsTests(unittest.TestCase):
    def test_replaces_every_occurrence_in_order(self):
        text = 'Text(selection.summary) / Text(selection.summary)'
        updated = patch.replace_snippets(text, 'ContentView.swift', [
            ('Text(selection.summary)', 'Text(MockSelection.summary)'),
        ])
        self.assertEqual(
            updated,
            'Text(MockSelection.summary) / Text(MockSelection.summary)',
        )

    def test_status_clock_edits_do_not_collide(self):
        # The decision call contains "at: context.date" followed by a comma.
        # The trailing argument is "at: context.date)". The second replacement
        # has to run after the first, or it rewrites the call and then misses.
        line = (
            'statusSummary(model.snapshot.decision(at: context.date, '
            'calendar: .autoupdatingCurrent), at: context.date)'
        )
        updated = patch.replace_snippets(line, 'ContentView.swift', [
            ('model.snapshot.decision(at: context.date, calendar: .autoupdatingCurrent)',
             'model.snapshot.decision(at: MockUsage.now, calendar: .autoupdatingCurrent)'),
            ('at: context.date)', 'at: MockUsage.now)'),
        ])
        self.assertEqual(
            updated,
            'statusSummary(model.snapshot.decision(at: MockUsage.now, '
            'calendar: .autoupdatingCurrent), at: MockUsage.now)',
        )

    def test_missing_snippet_names_the_file_and_text(self):
        with self.assertRaises(AssertionError) as caught:
            patch.replace_snippets('hello', 'Editors.swift', [('missing', 'x')])
        self.assertEqual(str(caught.exception), "Editors.swift: 'missing' not found")

    def test_rewrite_leaves_the_file_unchanged_when_a_later_snippet_is_missing(self):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            path = directory / 'Editors.swift'
            original = 'alpha beta'
            path.write_text(original)
            with self.assertRaises(AssertionError):
                patch.rewrite(directory, 'Editors.swift', [('alpha', 'ALPHA'), ('missing', 'nope')])
            self.assertEqual(path.read_text(), original)


class SimulatorBannerTests(unittest.TestCase):
    def test_removes_only_the_first_block_and_keeps_the_following_indent(self):
        source = (
            'start\n'
            '    #if targetEnvironment(simulator)\n'
            '    banner\n'
            '    #endif\n'
            'middle\n'
            '\t#if targetEnvironment(simulator)\n'
            '\tsecond\n'
            '\t#endif\n'
            'end'
        )
        self.assertEqual(patch.drop_simulator_banner(source), (
            'start\n'
            'middle\n'
            '\t#if targetEnvironment(simulator)\n'
            '\tsecond\n'
            '\t#endif\n'
            'end'
        ))

    def test_stops_at_the_first_endif(self):
        source = '\n#if targetEnvironment(simulator)\none\n#endif\n#if targetEnvironment(simulator)\ntwo\n#endif'
        self.assertEqual(
            patch.drop_simulator_banner(source),
            '\n#if targetEnvironment(simulator)\ntwo\n#endif',
        )

    def test_leaves_text_without_a_leading_newline_before_the_directive(self):
        source = '#if targetEnvironment(simulator)\nbody\n#endif\nrest'
        self.assertEqual(patch.drop_simulator_banner(source), source)

    def test_leaves_an_inline_directive_alone(self):
        source = 'code #if targetEnvironment(simulator)\nbody\n#endif\n'
        self.assertEqual(patch.drop_simulator_banner(source), source)


class ReportPreviewTests(unittest.TestCase):
    def test_copies_usage_scope_and_today_view_with_wider_access(self):
        report = (
            'import DeviceActivity\n'
            '\n'
            'private enum UsageScope {\n'
            '    case selected, total\n'
            '}\n'
            '\n'
            'private struct TodayReport {}\n'
            '\n'
            'private struct TodayUsageView: View {\n'
            '    let scope: UsageScope\n'
            '    private enum Nested { case a }\n'
            '}\n'
            '\n'
            'private struct TodayUsageView: Extra {}\n'
        )
        self.assertEqual(patch.report_preview(report), (
            'import BlockingCore\n'
            'import SwiftUI\n'
            '\n'
            'enum UsageScope {\n'
            '    case selected, total\n'
            '}\n'
            '\n'
            'struct TodayUsageView: View {\n'
            '    let scope: UsageScope\n'
            '    private enum Nested { case a }\n'
            '}\n'
            '\n'
            'private struct TodayUsageView: Extra {}\n'
        ))

    def test_scope_match_stops_at_the_first_brace(self):
        report = (
            'private enum UsageScope { case selected } trailing }\n'
            'private struct TodayUsageView: View {}\n'
        )
        preview = patch.report_preview(report)
        self.assertIn('enum UsageScope { case selected }\n', preview)
        self.assertNotIn('trailing', preview)

    def test_missing_scope_reports_the_declaration(self):
        with self.assertRaises(AssertionError) as caught:
            patch.report_preview('private struct TodayUsageView: View {}\n')
        self.assertEqual(str(caught.exception), 'UsageScope declaration not found')

    def test_missing_view_is_an_index_error(self):
        with self.assertRaises(ValueError):
            patch.report_preview('private enum UsageScope { case selected }\n')


class AdaptTests(unittest.TestCase):
    def test_cli_matches_the_existing_preview_output(self):
        report = ROOT / 'Extensions/ActivityReport/ActivityReportExtension.swift'
        report_before = report.read_bytes()
        with tempfile.TemporaryDirectory() as tmp:
            source = Path(tmp) / 'src'
            copy_app_sources(source)
            extra = source / 'Fixture.swift'
            extra.write_text('untouched\n')
            subprocess.run(
                [sys.executable, '-I', str(SCRIPT), str(source)],
                check=True,
            )
            self.assertEqual(report.read_bytes(), report_before)
            self.assertEqual(extra.read_text(), 'untouched\n')
            for name, digest in EXPECTED_SHA256.items():
                data = (source / name).read_bytes()
                self.assertEqual(hashlib.sha256(data).hexdigest(), digest, name)

            content = (source / patch.CONTENT_VIEW).read_text()
            editors = (source / patch.EDITORS).read_text()
            preview = (source / patch.REPORT_PREVIEW).read_text()
            self.assertNotIn('#if targetEnvironment(simulator)', content)
            self.assertEqual(content.count('Text(MockSelection.summary)'), 2)
            self.assertNotIn('Text(selection.summary)', content)
            self.assertNotIn('!selection.isEmpty', content)
            self.assertNotIn('DeviceActivityReport', content)
            self.assertNotIn('let calendar = Calendar.autoupdatingCurrent', content)
            self.assertIn(
                'statusSummary(model.snapshot.decision(at: MockUsage.now, '
                'calendar: .autoupdatingCurrent), at: MockUsage.now)',
                content,
            )
            self.assertIn('TodayUsageView(summary: MockUsage.selected, scope: .selected)', content)
            self.assertIn('TodayUsageView(summary: MockUsage.total, scope: .total)', content)
            self.assertIn('                    MockSelection.rows', editors)
            self.assertNotIn('Nothing selected', editors)
            self.assertEqual(editors.count('Text(MockSelection.summary)'), 1)
            self.assertEqual(editors.count('.disabled(model.working || selection.isEmpty)'), 0)
            self.assertEqual(editors.count('.disabled(model.working)'), 6)
            self.assertIn('guard !selection.isEmpty else {', editors)
            self.assertEqual(preview, patch.report_preview(report.read_text()))
            self.assertNotIn('TodayReport', preview)
            self.assertNotIn('ActivityReportExtension', preview)

    def test_failed_content_edit_keeps_only_the_banner_removal(self):
        with tempfile.TemporaryDirectory() as tmp:
            source = Path(tmp)
            content = (
                'Text(selection.summary)\n'
                '    #if targetEnvironment(simulator)\n'
                '    banner\n'
                '    #endif\n'
                'after\n'
            )
            (source / patch.CONTENT_VIEW).write_text(content)
            (source / patch.EDITORS).write_text('editors\n')
            with self.assertRaises(AssertionError) as caught:
                patch.adapt(source, ROOT / 'Extensions/ActivityReport/ActivityReportExtension.swift')
            self.assertIn('ContentView.swift:', str(caught.exception))
            rewritten = (source / patch.CONTENT_VIEW).read_text()
            self.assertNotIn('targetEnvironment(simulator)', rewritten)
            self.assertIn('Text(selection.summary)', rewritten)
            self.assertNotIn('MockSelection', rewritten)
            self.assertEqual((source / patch.EDITORS).read_text(), 'editors\n')
            self.assertFalse((source / patch.REPORT_PREVIEW).exists())

    def test_failed_editor_edit_keeps_the_content_and_report_writes(self):
        with tempfile.TemporaryDirectory() as tmp:
            source = Path(tmp)
            copy_app_sources(source)
            editors = (source / patch.EDITORS).read_text().replace(
                '.disabled(model.working || selection.isEmpty)',
                '.disabled(already)',
            )
            (source / patch.EDITORS).write_text(editors)
            with self.assertRaises(AssertionError) as caught:
                patch.adapt(source)
            self.assertIn('Editors.swift:', str(caught.exception))
            self.assertEqual((source / patch.EDITORS).read_text(), editors)
            content = (source / patch.CONTENT_VIEW).read_text()
            self.assertNotIn('#if targetEnvironment(simulator)', content)
            self.assertIn('Text(MockSelection.summary)', content)
            self.assertTrue((source / patch.REPORT_PREVIEW).is_file())

    def test_main_requires_a_source_directory(self):
        with self.assertRaises(IndexError):
            patch.main(['patch.py'])


if __name__ == '__main__':
    unittest.main()
