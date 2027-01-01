# Writing a record

Ask `description writeContract` before choosing a destination. Its `fields`
maps each type and description path to its input. Its `limitations` lists
branches that need a codec or a layout. A switch may select another branch.
This report needs no input bytes. Checking a particular record also evaluates
its conditions, parameters, sizes, counts, offsets and validation rules.

Give the value of every active field, including lengths and counts. Use a
collection for a repetition. Give parameters in declaration order. The
description supplies fixed contents, including positioned constants. The
writer evaluates conditions and repeat counts at the field's output
position. During construction, a constant can supply its size to a later
type argument when its condition holds. This works for single values and
repetitions. The writer stages preceding fields and earlier elements of
the same repetition. A child with a fixed size can use that size in
expressions before it has any input bytes.
The writer reserves space for the copies from the shared write budget.
After a checked write, automatic fields reflect the final conditions
and counts. This also applies when a check or preview supplies a
constant that was absent from the input. A later edit reevaluates its
condition and clears cached counts. A failed check restores the previous
defaults. If you assign the value yourself, you must also clear it when
its condition becomes false.

For a repetition that ends at a condition or the end of
the stream, supply the collection. A value instance is computed. A parse
instance is a separate field and can refer to an earlier stream. Opaque types
need a layout and custom processors need an inverse. Text needs one of the
[encodings that the reader supports](encodings.md).

## Change a field

```smalltalk
| description original copy |
description := KSDescription fromString: 'meta: {id: header}
seq:
 - {id: code, type: u2be}'.
original := description readBytes: #[0 7 42].
copy := original ksEditCopy.
copy at: 'code' put: 513.
copy ksBytes  "#[2 1 42]"
```

`ksEditCopy` rereads the original input of a top-level record at its
original bit offset. The output preserves earlier bytes and unused bits,
even when the previous read took bits from the other end of the byte.
Make the copy before editing. Use `at:put:` on the record that owns the
field. This clears cached computations and unassigned parse instances
throughout the tree.
Fetch a lazy record again after an edit. Changing an old reference raises
`KSConsistencyError` if its owner has cleared or replaced that record.
Replace a collection as a whole or edit one of its records. Direct changes
to a returned collection or byte array bypass invalidation. Do not change
the source byte array while the record uses it.

## Build a variable-length record

```smalltalk
| description record body issue |
description := KSDescription fromString: 'meta: {id: message}
seq:
 - {id: payload, type: part}
types:
 part:
  seq:
   - {id: length, type: u1}
   - {id: text, type: str, encoding: UTF-8, size: length}'.
record := description build: (Dictionary newFrom: {
    'payload' -> (Dictionary newFrom: { 'length' -> 1. 'text' -> 'café' }) }).
issue := [ record ksCheck ] on: KSConsistencyError do: [ :error | error ].
issue path.      "'payload.text'"
issue location.  "'message/types/part/seq/1'"
body := record at: 'payload'.
body at: 'length' put: (body at: 'text') utf8Encoded size.
record ksBytes  "#[5 99 97 102 195 169]"
```

Use `build:arguments:` for top-level parameters. Supply a dictionary for
a nested record. The selected case determines its type. The writer checks
its parent, root and arguments. Replace that dictionary when a change to
a discriminator or parameter selects a different record. Clear a field
that no longer applies with `at:put:` and `nil`. Use a `KSEnumValue`
for a known member. Unknown enum integers can pass unless validation
requires a member.

## Choose a destination

- `record ksCheck` runs the whole write in memory, including a reread.
  `KSConsistencyError` gives the field path, the zero-based index for an
  element, the description path and the reason.
- `record ksBytes` returns the checked byte array. `ksBytesOfSize:` gives
  the output stream a fixed length. Use it when the end of the stream
  determines a length. A retry with a different size recomputes values
  that depend on the stream size. Short values for an exact size are errors.
- `record ksWriteOn: stream` writes to a binary stream that answers
  `position`. The caller closes it. A short transfer signals
  `KSDestinationError`. A prefix can already be in the stream.
- `record ksWriteFile: 'message.bin'` writes and closes a temporary sibling
  before renaming it over the destination. If the file store cannot replace
  an existing file in one rename, the operation fails. It never deletes
  the old file first. Both transfers answer the number of bytes.

## Places and limits

A parse instance read from a file is a lazy view of the input. Assign the
instance or edit a field inside it to request a write. In a new record,
supply each active parse instance or call `ksDisable:` with its name.
Disabling an instance cancels any assignment to it. The verification read
follows active parse instances, including nested views, even without
explicit validation rules. An offset outside the output can therefore
fail a write after the sequence parsed successfully. An inactive instance
does not need a registered opaque type. When a view uses `_parent`,
two paths to the same bytes can have different results. The writer
checks the ancestors used by expressions before treating a return to
the same record as a cycle.
Two writes to the same bits must agree. Value instances have no bytes.

Gaps and unused bits retain the source at the same offsets. Replacing a
sized child keeps its source at that field and repetition index, including
the sources of nested children. For a positioned field the writer takes
the source from the selected stream at the final offset. You can change
the offset before or after editing the child. After moving a sized child,
call `ksCheck` before fetching its lazy fields. A successful check makes
them read the verified bytes at the new location. The original input
remains available to `ksEditCopy`. An invalid element can be replaced
without copying its spare bytes into the next element.
Without a source, gaps and unused bits
are zero. When the sequence ends at its original offset, the writer also
keeps the unmodelled tail. If that offset changes, the output ends at the
last write unless a size was given. Model any tail that must move.

An absent optional terminator can stay absent at the end of the stream.
If another field now follows, the writer adds the separator. When a
positioned write grows a terminated child, the writer places the next
field again using the new length. Conditions, sizes, validation and
overlap checks use the final positions. The writer rejects a
layout that still changes after eight passes.

An unmodified compressed field can keep its bytes only after the writer
checks that they decompress to its newly encoded contents. A different
compressed length can require an explicit change to a size field.

The writer allows 256 nested records, one million values per repetition
and a 64 MiB budget for buffers, substreams and repeated fixed contents.
It checks offsets and sizes before growing a buffer. Text is limited to
16,777,216 characters. A custom processor must supply `encode:` as the
inverse of `decode:`.

## Reference writer

Run `scripts/fetch-writer.sh` with Java 17 and Python 3. It builds the
[official compiler](https://github.com/kaitai-io/kaitai_struct_compiler/tree/469a5bcbe7122066c774e3f85cb6e0e1a98d8dc5)
from its JVM and shared sources. It uses the
[Python runtime](https://github.com/kaitai-io/kaitai_struct_python_runtime/tree/54076c90b5c81348c0d4d005d769247d0497a007)
and [writing tests](https://github.com/kaitai-io/kaitai_struct_tests/tree/8c9dc3dca19b865ab2be69e26decebd7cb693be1/spec/python/specwrite)
in separate checkouts with their licences. Compiler 0.11 rejects the large
unsigned integer in `enum_long_range_u`. The newer compiler still refuses
five UTF-16 formats with multibyte terminators. No writer test imports them.

[The inventory](../scripts/writer-cases.tsv) gives each unittest ID, format,
input, method origin and Python outcome. Discovery checks the whole table.
See `references/writer/python.log` for the assertions and tracebacks. A
skipped round trip says the input cannot be parsed. It is never a write.
The inherited test forces the instances and compares values after a reread.
The manual tests also check exact bytes, construction, edits and failures.

The pinned Python run has these differences from its own tests.

- `bytes_eos_pad_term` misses nine consistency checks and raises ValueError
  instead of EOFError for four oversized values.
- `process_rotate` detects a size mismatch only at write time.
- `cast_to_top` follows a recursive instance until the dump depth limit.
- `instance_io_user_earlier` gets a zero length for a four-byte instance.
- `io_local_var` overwrites two bytes of a field with zeros.
- `switch_repeat_expr_invalid` indexes a missing element.
