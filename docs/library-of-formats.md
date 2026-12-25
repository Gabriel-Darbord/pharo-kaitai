# Read a real file with a description of the library

The [library of formats](https://formats.kaitai.io) of Kaitai Struct has
descriptions for many file formats. They are not in this project, because each
has its own licence. Get them with Git:

```sh
git clone https://github.com/kaitai-io/kaitai_struct_formats.git
```

Many descriptions import others. An import that starts with `/`, such as
`/icc_4`, is looked for in the folders that you give as import paths. For the
library, that is its top folder:

```smalltalk
| library png image |
library := 'kaitai_struct_formats' asFileReference.
png := KSDescription
	fromFile: library / 'image' / 'png.ksy'
	importPaths: { library }.
image := png readFile: 'logo.png'.
image valueAt: 'ihdr.width'.
image valueAt: 'ihdr.color_type'.
(image at: 'chunks') collect: [ :each | each at: 'type' ]
```

Look at the structure in the inspector to find the names of the fields. The
website of the library shows each format as a diagram too.

## When the file does not match

The error says which field failed, and where:

> expected #[4], but found #[2], in chunks[0].body.profile.header.version.major,
> at offset 9 of the unpacked data

This PNG file has a colour profile of version 2, and the library only describes
version 4. The fields that were read before the error are kept:

```smalltalk
[ png readFile: 'old-profile.png' ]
	on: KSReadError
	do: [ :error | error topStruct valueAt: 'ihdr.width' ]
```

## Which formats work

Every description of the library loads. A test checks this for the version of
the library that `scripts/fetch-references.sh` names.
[How the project is checked](checks.md) says for which formats the values of
real files are compared with those of the official compiler.
