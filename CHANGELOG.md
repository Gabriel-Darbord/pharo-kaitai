# Changes

## Unreleased

- Reuse real files in CI after checking their checksums. Report the address
  when a download fails.
- Build and edit binary records with interpreted or generated classes.
  Check the record, preview changes and write bytes, a stream or a file.
- Compare both writers with the pinned Python suite and seeded records.

- Load a description of a binary format in the language of Kaitai Struct, from
  a file or from a text. All mistakes that can be found without data are found
  here.
- Read data with a description, and ask for its fields by name.
- Generate Pharo classes from a description. They need the package
  `Kaitai-Runtime` only.
- See the fields of a structure beside its bytes in the inspector.
- Write `process` routines and opaque types in Pharo.
- Limit the depth, the repetitions and the unpacked size of one read.
