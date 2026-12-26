# Writing a record

Ask `description writeContract` before choosing a destination. Its `fields`
maps each type and description path to its input. Its `limitations` lists
branches that need a codec or a layout. A switch may select another branch.
This report needs no input bytes. Checking a particular record also evaluates
its conditions, parameters, sizes, counts, offsets and validation rules.

Give the value of every active field, including lengths and counts. Use a
collection for a repetition. Give parameters in declaration order. The
description supplies fixed contents. A value instance is computed. A parse
instance is a separate field and can refer to an earlier stream. Opaque types
need a layout and custom processors need an inverse. Text needs one of the
encodings that the reader supports.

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
