"""Read the Pharo output with the pinned Python implementation."""
import importlib
import io
import json
import os
from pathlib import Path
import sys

ROOT = Path(os.environ.get('KAITAI_REFERENCES', 'references')).resolve()
OUT = ROOT / 'writer'
os.chdir(ROOT / 'tests')
sys.path[:0] = [str(OUT / 'python_runtime'), str(OUT / 'generated'),
                str(Path('spec/python').resolve()), str(Path('spec/python/extra').resolve())]
from specwrite.common_spec import CommonSpec


def dump(cls, data):
    obj = cls.from_io(io.BytesIO(data))
    obj._read()
    return CommonSpec.Base.dump_struct(obj)


def check():
    rows = json.loads((OUT / 'cases.json').read_text())
    exceptions = {'cast_to_top': 'recursion depth limit reached',
                  'switch_repeat_expr_invalid': 'list index out of range'}
    for path in ('interpreted', 'generated'):
        results = [line.split('\t') for line in (OUT / (path + '.tsv')).read_text().splitlines()]
        if [r[0] for r in results] != [row['id'] for row in rows]:
            raise ValueError(f'{path}: wrong IDs or incomplete run')
        remaining = exceptions.copy()
        for row, (case, result) in zip(rows, results):
            mode = row['mode']
            if mode in ('skip', 'reject'):
                if mode != result:
                    raise ValueError(case)
            else:
                data = bytes.fromhex(result)
                if 'exact' in row and data != bytes(row['exact']):
                    raise ValueError(case)
                if mode == 'roundtrip' or 'tree' in row:
                    module, test, _ = case.rsplit('.', 2)
                    cls = getattr(importlib.import_module(module), test)().struct_class
                    if 'tree' in row:
                        if dump(cls, data) != row['tree']:
                            raise ValueError(f'{case}: manually assigned fields changed')
                        print(path, mode, case)
                        continue
                    original = Path(row['source']).read_bytes()
                    try:
                        expected = dump(cls, original)
                    except (RuntimeError, IndexError) as error:
                        if remaining.pop(row['format'], None) != str(error) or data != original:
                            raise
                    else:
                        if expected != dump(cls, data):
                            raise ValueError(f'{case}: Python fields changed')
            print(path, mode, case)
        if remaining:
            raise ValueError(f'stale exceptions: {remaining}')


if __name__ == '__main__':
    check()
