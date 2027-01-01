# How the project is checked

The tests of the project itself need nothing but the image. The other checks
need files that scripts fetch into the folder `references`. The environment
variable `KAITAI_REFERENCES` can name another folder.

| Baseline group | Needs | Checks |
| --- | --- | --- |
| `Tests` | nothing | the parts of the project |
| `Official` | `scripts/fetch-writer.sh` | official reader and writer tests, and every format of the library |
| `Files` | the three setup commands below | real files, damaged files, seeded writes, planted faults |

`scripts/fetch-real-files.sh` also needs Java and Python 3. They run the
official compiler for the comparison. The library itself never uses them.

CI runs `Tests` and `Official` on every Pharo version of the badge, and `Files`
on Pharo 14.

## Writing

Run the setup commands from the repository root before loading the test
groups. The first command is enough for the Official group.

```sh
scripts/fetch-writer.sh
scripts/fetch-real-files.sh
python3 -I scripts/cross-write.py
```

After running Official, run `python3 -I scripts/check-writer.py`. After
Files, run `python3 -I scripts/cross-write.py check`. CI does both.

- The same compiler builds Python readers and writers for Big5 and EUC-KR.
  `KSEncodingComparisonTest` checks the text, errors and output bytes on
  both Pharo paths for every one- and two-byte input and the extended
  Hangul syllables. See [Text encodings](encodings.md) for the counts.
- [The writer report](writing.md#reference-writer) explains the Python
  outcomes. The runner captures manual values at the test boundary and
  expected bytes at the assertion. It passes no Python code to Pharo.
  Both Pharo paths report by ID in `references/writer`. Each rejected
  input must fail a write check. Each skipped round trip must fail to read.
  The short stream cases check the failing field and the requested and
  available byte counts when the test specifies them. The bit cases also
  check the position reached before the failed write.
- The round trips compare field dumps after forcing instances. Python
  also reads the Pharo output and compares it with the original. For
  `cast_to_top` and `switch_repeat_expr_invalid`, Python cannot finish the
  original dump. These two require the known error and identical bytes.
- The seeded exchange varies byte order, signedness, integer width and
  bit order. Python writes each input. Pharo checks all fields, including
  computed fields, edits a nested number or constructs a new record, then
  rejects an out-of-range twin. Python checks the result and compares
  unaffected bytes by offset. A difference names the case and field tree
  or offset.
- Both Pharo paths must reproduce each valid manifest file byte for
  byte. `KSRealWriteTest>>failedReads` names each rejected input and error.
  Two ZIP files end inside an extra field. The ICC file and the profile
  inside one PNG have the wrong major version. One NITF file has invalid
  UTF-8 and another has a different signature. The event log and tracker
  module end before a required field. A new success also fails this list.
- `KSRealWriteTest>>failedViews` and `failedPositions` list files whose
  sequence parses but whose lazy records fail to read. The VFAT date
  has day zero. The PCX palette and S3M instrument have different signatures.
  The LVM2 data and TGA author name contain invalid text. A TrueType
  glyph name, a PCF property and a JPEG Exif directory need more bytes
  than the file provides. Two SQLite files fail when reading a column
  as text.
  The Python dump must report an error on the same view. Both Pharo paths
  must fail when reading that view from the original and reject the write
  at the same field.
- The writer fault tests reverse bit order, suppress invalidation of a
  cached length and reuse a raw substream after changing its contents.

## The official tests

`KSOfficialTestGenerator` makes Pharo tests from the
[official tests](https://github.com/kaitai-io/kaitai_struct_tests) of Kaitai
Struct, at the commit that `scripts/fetch-references.sh` names. Nobody writes or
edits them by hand, and a test checks this. To make them again:

```smalltalk
KSOfficialTestGenerator new generate
```

- Each specification in `spec/ks` becomes a test. It runs twice: with the
  interpreter, and with generated classes.
- Each description in `formats` without a specification becomes a test that
  loads it.
- Each description in `formats_err` becomes a test that expects the error, or
  the warning, at the place the case names. The words may differ.

These cases are left out. `KSOfficialTestGenerator>>leftOut` has the list:

| Case | Reason |
| --- | --- |
| `formats_err/expr_sizeof_value_dynamic3` | The case names no place, and the official compiler stops with an internal error. The project has its own test of this mistake. |
| `formats_err/params_def_subtype_imported` | It is a valid description, which other cases import. |
| `formats_err/params_def_top_imported` | It is a valid description, which other cases import. |

One specification has a wrong name inside, which the official translator does
not notice. `KSOfficialTestGenerator>>corrections` says which, and corrects it.

## Real files

`scripts/real-files.tsv` lists real files, each with its description, its
checksum, its size and its address at a fixed commit. The official compiler,
version 0.11, makes Python classes from the same descriptions.
`scripts/dump_with_python.py` writes every value that they read as text, with
its place in the file. `KSValueDump` writes the same text from Pharo, and the
tests compare the two line by line.

CI caches only the downloaded files. Each file has its SHA-256 as its
name, so a change to the table can reuse files from the previous run.
The script checks every row on every run. It downloads a file again if it
is missing or its checksum differs. If it cannot get the expected bytes,
it prints the address and fails the job.

- The interpreter must have the same values and the same places. Generated
  classes must have the same values.
- When Python stops with an error, Pharo must stop too, after the same values.
- Some descriptions lead to new structures without end, and some files have
  very many values. The comparison stops after 100,000 lines of a file, in
  Python and in Pharo.
- `wmf` and `regf` cannot be compared: the Python code that the compiler makes
  from them has syntax errors.

To add a file, add its row to the table, and run the script again.

## Damaged files

`KSDamagedFile` changes, cuts, removes and repeats parts of the real files. The
number of a damaged file is the seed of its damage, so each can be made again.
Every one must give a result or a `KSReadError`, in bounded time and memory, and
the interpreter and the generated classes must agree on all values and on the
error.

## Planted faults

`KSPlantedFault` makes the reader wrong for a moment: the wrong order of bits, a
wrong `_parent`, or a terminator that is not consumed. The official tests and
the real files must both find each of them.
