# Text encodings

Use `encoding: Big5` or `encoding: EUC-KR` on a `str` or `strz` field, or
set the default in `meta`. Sizes and positions count bytes. Both encodings
use a one-byte terminator. Invalid bytes raise `KSEncodingError` on the
field. A write that cannot represent the text raises `KSConsistencyError`
before replacing the destination. This includes errors in lazy fields
found during [write verification](writing.md).

The other encodings are ASCII, UTF-8, UTF-16 and UTF-32 with explicit byte
order, ISO 8859 parts 1–11 and 13–16, Windows 1250–1258, IBM437, IBM866
and Shift_JIS.

## Big5 and EUC-KR

The Runtime group loads the Core group of
[pharo-encoding](https://github.com/Gabriel-Darbord/pharo-encoding/tree/fdbc957fda977d66a0c69a19b43cd6d5d276a2cb).
Kaitai uses its pair tables directly, without web label selection, byte
order mark detection or replacement characters. The adjustments below
come from comparing the tables with CPython 3.15.3.

- **Big5** keeps 13,450 pairs unchanged. Python rejects 4,880 entries
  of the web index and the four web pairs that produce two characters.
  Its range is A140–F9D5 with gaps at A3C0–A3FE and C7FD–C8FE. It reads
  11 signs in A1 and A2 differently, and assigns 249 different characters
  in C6A1–C7FC. The writer takes the higher pair for each duplicate.
- **EUC-KR** keeps 8,225 pairs unchanged. Python rejects 8,822 Windows
  extension pairs and treats A4 D4 as the start of an eight-byte Hangul
  syllable. Three A4 pairs follow it for the initial consonant, vowel and
  final consonant. A4 D4 in the last position means no final consonant.
  Python writes the 8,822 extra syllables this way. It can also encode
  U+3164 as A4 D4 alone. A lone filler fails to read, so Kaitai's record
  verification rejects that edit.

For writing, the two Big5 tables agree on 13,569 characters. They give
256 characters different bytes. Python alone writes 9 characters and
the web encoder alone writes 956. Both EUC-KR encoders accept the same
17,176 characters. Only the 8,822 extended syllables differ. Kaitai builds
the reverse tables from the Python-compatible pairs and handles the
Hangul sequences separately.

## Comparison with the official Python reader and writer

The [Official checks](checks.md) generate a single text field for each
encoding. They compare both Pharo paths with Python on all 256 one-byte
and 65,536 two-byte inputs per encoding. The accepted totals include
ASCII bytes and pairs of ASCII bytes.

| Encoding | Accepted | Rejected | Written with different bytes |
| --- | ---: | ---: | ---: |
| Big5 | 30,222 | 35,570 | 4 |
| EUC-KR | 24,737 | 41,055 | 0 |

The four changes agree with the Python writer.

| Big5 input | Character | Output |
| --- | --- | --- |
| A1 FE | U+FF0F | A2 41 |
| A2 40 | U+FF3C | A2 42 |
| A2 CC | U+5341 | A4 51 |
| A2 CE | U+5345 | A4 CA |

The checks also write, read and rewrite every eight-byte Hangul syllable
that the Python writer produces. All 8,822 keep their bytes.
