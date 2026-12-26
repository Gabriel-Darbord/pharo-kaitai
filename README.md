# Kaitai Struct for Pharo

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-kaitai/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-kaitai/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

Read, edit and write binary files from a description of their format.

[Kaitai Struct](https://kaitai.io) describes a binary format in a `.ksy` file.
Its [library of formats](https://formats.kaitai.io) has descriptions of images,
archives, executables, file systems, network packets and more. This project
uses pure Pharo at run time. The checks use the
[official Kaitai Struct compiler](https://github.com/kaitai-io/kaitai_struct_compiler)
and its Python writer.

## Example

This description has a list of names. Each name has its length in front of it.

```smalltalk
| description parcel |
description := KSDescription fromString: 'meta:
  id: parcel
  endian: le
seq:
  - id: magic
    contents: PAR
  - id: num_items
    type: u2
  - id: items
    type: item
    repeat: expr
    repeat-expr: num_items
types:
  item:
    seq:
      - id: len_name
        type: u1
      - id: name
        type: str
        size: len_name
        encoding: UTF-8
'.
parcel := description readBytes: #[ 80 65 82 2 0 3 98 111 120 3 99 97 110 ].
parcel at: 'num_items'.              "2"
(parcel valueAt: 'items[1]') at: 'name' put: 'tin'.
parcel ksBytes  "#[80 65 82 2 0 3 98 111 120 3 116 105 110]"
```

Inspect `parcel` to see its fields beside the bytes:

![The inspector shows a GIF file: the tree of its fields is on the left, the bytes are on the right, and the bytes of the selected field are marked.](docs/images/inspector.png)

## Install

```smalltalk
Metacello new
	baseline: 'Kaitai';
	repository: 'github://Gabriel-Darbord/pharo-kaitai:main/src';
	load
```

This loads the group `Core`. A program that ships only generated classes loads
the group `Runtime` instead.

## What it does

- It reads the whole language of `.ksy` files: types, instances, enumerations,
  parameters, imports, validation, and the expression language.
- It finds the mistakes in a description when it loads the description, before
  it reads any data. The error names the place in the file.
- It interprets a description at once, or makes Pharo classes from it. Both
  give the same answers.
- Data that is damaged gives an error with the path of the field and the
  offset. A description cannot run code that you did not write for it.

## What it does not do

- It does not infer lengths or offsets when you change a field.
- It reads the whole file into memory.
- It does not decode texts in Big5 and EUC-KR.

[What is left out](docs/left-out.md) has the details, and the differences to
the official compiler.

## Documentation

- [Build, check and write a record](docs/writing.md)
- [A first description](docs/first-description.md)
- [Read a real file with a description of the library](docs/library-of-formats.md)
- [Generate classes](docs/generated-classes.md)
- [The fields beside the bytes, in the inspector](docs/inspector.md)
- [Your own `process` routines and types](docs/own-routines.md)
- [Errors, and data you do not trust](docs/errors-and-limits.md)
- [What is left out](docs/left-out.md)
- [How the project is checked](docs/checks.md)
- [Changes](CHANGELOG.md)

## Licence

The code is under the [MIT licence](LICENSE). The package
`Kaitai-Tests-Official` is made from the official tests of Kaitai Struct, which
are under the MIT licence too: see [NOTICE](NOTICE). The formats of the library
each have their own licence, and none of them is in this repository.
