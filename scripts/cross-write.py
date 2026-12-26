"""Generate deterministic records in Python, then read the output from Pharo."""
import importlib
import io
import itertools
import json
import os
from pathlib import Path
import random
import subprocess
import sys

ROOT = Path(os.environ.get('KAITAI_REFERENCES', 'references')).resolve() / 'writer'
DIR = ROOT / 'cross'
sys.path[:0] = [str(ROOT / 'python_runtime'), str(DIR)]
from kaitaistruct import KaitaiStream

FORMATS = list(itertools.product(('be', 'le'), ('u', 's'), (1, 2, 4, 8), ('be', 'le')))


def compile_formats():
    DIR.mkdir(exist_ok=True)
    inputs = []
    for index, (order, kind, width, bits) in enumerate(FORMATS):
        file = DIR / f'cross_{index}.ksy'
        file.write_text(f"""meta:
  id: cross_{index}
  endian: {order}
  bit-endian: {bits}
seq:
  - {{id: mode, type: b3}}
  - {{id: flags, type: b5}}
  - {{id: body, type: entry}}
  - {{id: tail, type: u2}}
types:
  entry:
    seq:
      - {{id: number, type: {kind}{width}}}
      - {{id: length, type: u1}}
      - {{id: text, type: str, encoding: UTF-8, size: length}}
    instances:
      next_length:
        value: length + 1
instances:
  total:
    value: body.next_length + mode
""")
        inputs.append(str(file))
    subprocess.run(['java', '-XX:ActiveProcessorCount=2', '-cp', f'{ROOT}/lib/*:{ROOT}/classes',
                    'io.kaitai.struct.JavaMain', '-t', 'python', '--read-write',
                    '-d', str(DIR), *inputs], check=True)


def record_type(i):
    return getattr(importlib.import_module(f'cross_{i}'), f'Cross{i}')


def tree(obj):
    return dict(mode=obj.mode, flags=obj.flags, tail=obj.tail, total=obj.total,
                body=dict(number=obj.body.number, length=obj.body.length,
                          text=obj.body.text, next_length=obj.body.next_length))


def generate():
    compile_formats()
    importlib.invalidate_caches()
    rng = random.Random(217799)
    with (DIR / 'inputs.jsonl').open('w') as stream:
        for i in range(5000):
            idx = i % len(FORMATS)
            _, kind, width, _ = FORMATS[idx]
            cls = record_type(idx)
            root = cls()
            root.mode = rng.randrange(8)
            root.flags = rng.randrange(32)
            root.tail = rng.randrange(65536)
            body = root.body = cls.Entry(None, root, root)
            lower = 0 if kind == 'u' else -(1 << (width * 8 - 1))
            upper = lower + (1 << (width * 8)) - 1
            body.number = rng.randint(lower, upper)
            body.text = ''.join(rng.choices('abéカ', k=rng.randrange(16)))
            body.length = len(body.text.encode())
            body._check()
            root._check()
            out = KaitaiStream(io.BytesIO(bytes(4 + width + body.length)))
            root._write(out)
            data = out.to_byte_array()
            before = tree(root)
            edit = i // len(FORMATS) % 2 == 0
            if edit:
                body.number = lower if body.number != lower else upper
            row = [idx, edit, data.hex(), before, tree(root), width, upper + 1]
            print(json.dumps(row), file=stream)


def compare(expected, actual, path):
    if isinstance(expected, dict):
        for key, value in expected.items():
            compare(value, actual[key], f'{path}.{key}')
    elif actual != expected:
        raise ValueError(f'{path}: expected {expected}, got {actual}')


def check():
    rows = (DIR / 'inputs.jsonl').read_text().splitlines()
    if len(rows) != 5000:
        raise ValueError('incomplete input')
    for method in ('generated', 'interpreted'):
        outputs = (DIR / f'{method}.hex').read_text().splitlines()
        if len(outputs) != len(rows):
            raise ValueError(f'{method}: missing results')
        for i, (row, result) in enumerate(zip(rows, outputs)):
            idx, edit, original, _, expected, width, _ = json.loads(row)
            data = bytes.fromhex(result)
            obj = record_type(idx).from_io(io.BytesIO(data))
            obj._read()
            compare(expected, tree(obj), f'{method} case {i}')
            old = bytes.fromhex(original)
            if len(data) != len(old):
                raise ValueError(f'{method} case {i}: length changed')
            for pos, byte in enumerate(data):
                if edit and 1 <= pos <= width:
                    continue
                if old[pos] != byte:
                    raise ValueError(f'{method} case {i}, offset {pos}: {old[pos]} != {byte}')
        print(method, len(rows), 'trees and unchanged regions agree')


if __name__ == '__main__':
    if sys.argv[1:] == ['check']:
        check()
    else:
        generate()
