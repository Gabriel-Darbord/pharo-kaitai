"""Generate strict text cases with the pinned Kaitai Python reader and writer."""
import importlib
import io
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(os.environ.get('KAITAI_REFERENCES', 'references')).resolve() / 'writer'
DIR = ROOT / 'encodings'
sys.path[:0] = [str(ROOT / 'python_runtime'), str(DIR)]
from kaitaistruct import KaitaiStream


def compile_formats():
    DIR.mkdir(exist_ok=True)
    inputs = []
    for name in ('Big5', 'EUC-KR'):
        path = DIR / (name.lower().replace('-', '') + '.ksy')
        path.write_text(f"""meta: {{id: {path.stem}, encoding: {name}}}
seq:
  - {{id: text, type: str, size-eos: true}}
""", encoding='ascii')
        inputs.append(path)
    subprocess.run(['java', '-XX:ActiveProcessorCount=2', '-cp', f'{ROOT}/lib/*:{ROOT}/classes',
                    'io.kaitai.struct.JavaMain', '-t', 'python', '--read-write',
                    '-d', str(DIR), *inputs], check=True)
    importlib.invalidate_caches()
    return inputs


def write(record, size):
    out = io.BytesIO(bytes(size))
    record._check()
    record._write(KaitaiStream(out))
    return out.getvalue()


def inputs_for(record_type, name):
    for size in (1, 2):
        for value in range(256 ** size):
            yield value.to_bytes(size, 'big')
    if name == 'euckr':
        # Ask the writer for each syllable outside the two-byte set.
        record = record_type()
        for code in range(0xac00, 0xd7a4):
            record.text = chr(code)
            if len(record.text.encode('euc-kr')) == 8:
                yield write(record, 8)


def generate(path):
    record_type = getattr(importlib.import_module(path.stem), path.stem.capitalize())
    accepted = rejected = changed = 0
    with path.with_suffix('.txt').open('w', encoding='ascii') as cases:
        for raw in inputs_for(record_type, path.stem):
            record = record_type(KaitaiStream(io.BytesIO(raw)))
            try:
                record._read()
            except UnicodeDecodeError:
                rejected += 1
                print(raw.hex(), file=cases)
                continue
            encoded = write(record, len(raw))
            accepted += 1
            changed += encoded != raw
            print(raw.hex(), record.text.encode().hex(), encoded.hex(), file=cases)
    print(path.stem, accepted, 'accepted,', rejected, 'rejected,', changed, 'rewritten')


if __name__ == '__main__':
    for source in compile_formats():
        generate(source)
