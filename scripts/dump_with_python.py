#!/usr/bin/env python3
"""Write what the official Python runtime reads from the files of real-files.tsv.

usage: dump_with_python.py REAL_FILES.tsv FILES_FOLDER PARSERS_FOLDER OUTPUT_FOLDER

The parsers are made by the official compiler with --read-pos --no-auto-read.
The class KSValueDump writes the same text from Pharo. Its comment describes
the lines.
"""
import math
import os
import struct
import sys
import threading
import zlib
from enum import IntEnum

MAXIMUM_LINES = 100000
MAXIMUM_DEPTH = 40


class EndOfDump(Exception):
    pass


def text_of(value):
    if value is None:
        return 'nil'
    if value is True:
        return 'true'
    if value is False:
        return 'false'
    if isinstance(value, IntEnum):
        return 'enum %d %s' % (int(value), value.name)
    if isinstance(value, int):
        return '%d' % value
    if isinstance(value, float):
        return 'float nan' if math.isnan(value) else 'float ' + struct.pack('>d', value).hex()
    if isinstance(value, (bytes, bytearray)):
        if len(value) <= 32:
            return 'bytes ' + value.hex()
        return 'bytes %d crc %d' % (len(value), zlib.crc32(value))
    if isinstance(value, str):
        return 'string ' + ''.join(
            c if 32 <= ord(c) < 127 and c != '\\' else '\\{%X}' % ord(c) for c in value)
    if type(value).__name__ == 'KaitaiStream':
        return 'stream'
    raise TypeError(type(value))


class Dump:
    def __init__(self, out):
        self.out = out
        self.lines = 0
        self.seen = {}

    def line(self, path, text):
        if self.lines >= MAXIMUM_LINES:
            self.out.write('...\n')
            raise EndOfDump()
        self.lines += 1
        self.out.write('%s = %s\n' % (path, text))

    def reference(self, value):
        if value is None:
            return 'nil'
        return '-> ' + self.seen[id(value)][0] if id(value) in self.seen else '-> ?'

    def value(self, path, value, depth):
        if isinstance(value, list):
            self.line(path, 'list %d' % len(value))
            for i, each in enumerate(value):
                self.value('%s[%d]' % (path, i), each, depth)
        elif hasattr(value, '_debug'):
            self.structure(path, value, depth)
        else:
            self.line(path, text_of(value))

    def structure(self, path, value, depth):
        if id(value) in self.seen:
            return self.line(path, self.reference(value))
        self.seen[id(value)] = (path or 'top', value)
        self.line(path or 'top', 'struct ' + type(value).__name__)
        if depth >= MAXIMUM_DEPTH:
            return
        prefix = path + '.' if path else ''
        self.line(prefix + '_parent', self.reference(value._parent))
        self.line(prefix + '_root', self.reference(value._root))
        arguments = type(value).__init__.__code__.co_varnames
        for name in arguments[1:arguments.index('_io')]:
            self.value(prefix + name, getattr(value, name), depth + 1)
        for name in value.SEQ_FIELDS:
            self.value(prefix + name, getattr(value, name, None), depth + 1)
            self.place(prefix + name, value._debug.get(name))
        for name in sorted(n for n, v in vars(type(value)).items() if isinstance(v, property)):
            try:
                found = getattr(value, name)
            except Exception:
                self.line(prefix + name, 'error')
                continue
            self.value(prefix + name, found, depth + 1)
            self.place(prefix + name, value._debug.get('_m_' + name))

    def place(self, path, bounds):
        """The bytes of a field that was read. A place does not count as a line."""
        if bounds and 'start' in bounds and 'end' in bounds:
            self.out.write('%s @ %d..%d\n' % (path, bounds['start'], bounds['end']))


def dump(name, data_file, output_file):
    from kaitaistruct import BytesIO, KaitaiStream
    class_name = ''.join(part.capitalize() for part in name.split('_'))
    parser = getattr(__import__(name), class_name)
    with open(data_file, 'rb') as file:
        data = file.read()
    with open(output_file, 'w', encoding='ascii') as out:
        value = parser(KaitaiStream(BytesIO(data)))
        try:
            value._read()
        except Exception as error:
            out.write('error\n')
            print('%s: %s: %s' % (name, type(error).__name__, str(error)[:100]))
        try:
            Dump(out).structure('', value, 0)
        except EndOfDump:
            pass


def main():
    table, files, parsers, output = sys.argv[1:]
    sys.path.insert(0, parsers)
    os.makedirs(output, exist_ok=True)
    with open(table, encoding='ascii') as rows:
        for row in rows:
            if row.startswith('#') or not row.strip():
                continue
            description, checksum = row.split('\t')[:2]
            name = description.split('/')[-1]
            dump(name, os.path.join(files, checksum),
                 os.path.join(output, '%s-%s.txt' % (name, checksum[:12])))


if __name__ == '__main__':
    sys.setrecursionlimit(100000)
    threading.stack_size(512 * 1024 * 1024)
    thread = threading.Thread(target=main)
    thread.start()
    thread.join()
