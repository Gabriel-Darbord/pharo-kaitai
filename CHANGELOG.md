# Changes

## Unreleased

- Load a description of a binary format in the language of Kaitai Struct, from
  a file or from a text. All mistakes that can be found without data are found
  here.
- Read data with a description, and ask for its fields by name.
- Generate Pharo classes from a description. They need the package
  `Kaitai-Runtime` only.
- See the fields of a structure beside its bytes in the inspector.
- Write `process` routines and opaque types in Pharo.
- Limit the depth, the repetitions and the unpacked size of one read.
