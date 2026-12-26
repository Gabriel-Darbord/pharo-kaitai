"""Discover the actual unittest IDs, including overrides and inherited tests."""
import collections
import difflib
from pathlib import Path
import sys
import unittest

HERE = Path(__file__).resolve().parent
OUT = Path('../writer').resolve()
sys.path[:0] = [str(OUT / 'python_runtime'), str(OUT / 'generated'),
                str(Path('spec/python/extra').resolve())]


def cases(suite):
    for item in suite:
        if isinstance(item, unittest.TestSuite):
            yield from cases(item)
        else:
            yield item


def run():
    suite = unittest.defaultTestLoader.discover('spec/python/specwrite', top_level_dir='spec/python')
    tests = list(cases(suite))
    ids = {case.id() for case in tests}
    if len(tests) != len(ids) or unittest.defaultTestLoader.errors:
        raise RuntimeError(unittest.defaultTestLoader.errors or 'duplicate case ID')
    with (OUT / 'python.log').open('w') as log:
        result = unittest.TextTestRunner(stream=log, verbosity=2).run(suite)
    if result.testsRun != len(tests):
        raise RuntimeError('incomplete run')
    outcomes = {case.id(): reason for case, reason in result.skipped}
    for case, trace in result.errors + result.failures:
        message = next(line for line in trace.splitlines() if 'Error:' in line and not line.startswith(' '))
        outcomes[case.id()] = message.split(':')[0] if message.startswith('AssertionError') else message
    rows = []
    for case in tests:
        method = getattr(case, case._testMethodName)
        kind = 'inherited' if method.__module__.endswith('common_spec') else 'explicit'
        rows.append('\t'.join([case.id(), case.struct_class.__module__.split('.')[-1],
                               case.src_filename, kind, outcomes.get(case.id(), 'ok')]) + '\n')
    print(len(tests), 'cases', len(result.skipped), 'skips', len(result.failures), 'failures',
          len(result.errors), 'errors', collections.Counter(r.split('\t')[3] for r in rows))
    (OUT / 'inventory.tsv').write_text(''.join(rows))
    expected = (HERE / 'writer-cases.tsv').read_text().splitlines(True)
    if expected != rows:
        raise SystemExit(''.join(difflib.unified_diff(expected, rows, 'pinned', 'actual')))


if __name__ == '__main__':
    run()
