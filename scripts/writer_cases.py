"""Discover the actual unittest IDs, including overrides and inherited tests."""
import collections
import difflib
import json
import re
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


def fields(value):
    """Capture values only. Never copy raw substreams or execute fixture text."""
    from kaitaistruct import KaitaiStruct
    if isinstance(value, KaitaiStruct):
        return {key.removeprefix('_m_'): fields(item)
                for key, item in vars(value).items()
                if (not key.startswith('_') or key.startswith('_m_'))
                and not key.endswith('__enabled')}
    if isinstance(value, list):
        return list(map(fields, value))
    if isinstance(value, bytes):
        return {'$bytes': list(value)}
    return value


class Capture(unittest.TextTestResult):
    """Observe the inputs and expected results while the unmodified tests run."""
    def startTest(self, test):
        super().startTest(test)
        self.row = {'id': test.id(), 'format': test.struct_class.__module__.split('.')[-1],
                    'source': test.src_filename}
        self.fixtures.append(self.row)
        if test._testMethodName == 'test_read_write_roundtrip':
            self.row['mode'] = 'roundtrip'
        else:
            self.row['mode'] = 'build'
            sys.setprofile(self.observe)

    def stopTest(self, test):
        sys.setprofile(None)
        super().stopTest(test)

    def observe(self, frame, event, arg):
        name = frame.f_code.co_name
        local = frame.f_locals
        if event == 'return' and name == 'dump_struct' and arg is not None:
            self.row.setdefault('tree', arg)
        if event == 'return' and name.startswith('test_') and 'self' in local:
            obj = local.get('r', local.get('chunk'))
            if obj is not None and name != 'test_edit':
                self.row['values'] = fields(obj)
        if event != 'call':
            return
        if name in ('assertRaises', 'assertRaisesRegex'):
            self.row['mode'] = 'reject'
            self.row['raises'] = local['expected_exception'].__name__
            self.row['pattern'] = str(local.get('expected_regex'))
        if name == 'assertEqual' and self.row['format'].startswith('eof_exception_bits_'):
            self.row['position'] = local['second']
        if name in ('_write', '_write__seq') and local.get('io') is not None:
            self.row.setdefault('size', local['io'].size())
        if name == 'assert_byte_array_equal':
            self.row['exact'] = list(local['expected'])
        if name == 'test_edit':
            self.row['mode'] = 'edit'


def eof_expectation(row, pattern):
    fmt = row['format']
    if fmt == 'bytes_eos_pad_term':
        row['field'] = row['id'].split('.test_check_longer_')[1]
        return
    expected = re.fullmatch(r'\^requested to write (\d+) bytes, but only (\d+) bytes left in the stream\$', pattern)
    if not expected:
        raise ValueError(row['id'])
    requested, available = map(int, expected.groups())
    if fmt.startswith('eof_exception_bits_'):
        field = 'fail_bits'
        if row['position'] != row['size'] - available:
            raise ValueError(row['id'])
    else:
        field = {'u4': 'fail_int', 'bytes': 'buf'}[fmt.split('_')[-1]]
    row['path'] = ('envelope.' if fmt.startswith('eos_') else '') + field
    row['capacity'] = f'requested {requested}, available {available}'


def run():
    suite = unittest.defaultTestLoader.discover('spec/python/specwrite', top_level_dir='spec/python')
    tests = list(cases(suite))
    ids = {case.id() for case in tests}
    if len(tests) != len(ids) or unittest.defaultTestLoader.errors:
        raise RuntimeError(unittest.defaultTestLoader.errors or 'duplicate case ID')
    Capture.fixtures = []
    with (OUT / 'python.log').open('w') as log:
        result = unittest.TextTestRunner(stream=log, verbosity=2, resultclass=Capture).run(suite)
    if result.testsRun != len(tests):
        raise RuntimeError('incomplete run')
    outcomes = {case.id(): reason for case, reason in result.skipped}
    for case, trace in result.errors + result.failures:
        message = next(line for line in trace.splitlines() if 'Error:' in line and not line.startswith(' '))
        outcomes[case.id()] = message.split(':')[0] if message.startswith('AssertionError') else message
    for row in Capture.fixtures:
        if outcomes.get(row['id'], '').startswith('cannot use'):
            row['mode'] = 'skip'
        if row['mode'] == 'reject':
            pattern = row.pop('pattern')
            match = re.search(r'Check failed: (\w+),', pattern)
            if match:
                row['field'] = match[1]
            elif 'AttributeError' in row['raises']:
                row['field'] = 'str2' if row['format'] == 'str_encodings' else 'lines'
            elif 'Validation' in row['raises']:
                row['field'] = {'valid_fail_expr': 'bar', 'valid_fail_inst': 'inst'}.get(row['format'], 'foo')
            elif row['raises'] == 'EOFError':
                eof_expectation(row, pattern)
            else:
                raise RuntimeError(row)
        if row['mode'] in ('build', 'reject') and not row.get('values'):
            raise RuntimeError(row)
    (OUT / 'cases.json').write_text(json.dumps(Capture.fixtures, indent=1))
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
