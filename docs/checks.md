# How the project is checked

The tests of the project itself need nothing but the image. The other checks
need files that scripts fetch into the folder `references`. The environment
variable `KAITAI_REFERENCES` can name another folder.

| Baseline group | Needs | Checks |
| --- | --- | --- |
| `Tests` | nothing | the parts of the project |
| `Official` | `scripts/fetch-references.sh` | the official tests, and that every format of the library loads |
| `Files` | `scripts/fetch-real-files.sh` | real files, damaged files, planted faults |

`scripts/fetch-real-files.sh` also needs Java and Python 3. They run the
official compiler for the comparison. The library itself never uses them.

CI runs `Tests` and `Official` on every Pharo version of the badge, and `Files`
on Pharo 14.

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
