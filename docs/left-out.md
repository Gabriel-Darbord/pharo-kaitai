# What is left out

## Not there

- **Automatic repair.** [Writing](writing.md) checks lengths, offsets, counts
  and selected types. It cannot infer a missing inverse or an opaque layout.
  It does not compute checksums for the caller.
- **Reading a part of a large file.** The whole file is read into memory first.
- **Two encodings.** Texts in Big5 and EUC-KR give a `KSUnknownEncodingError`
  when they are read. The rest of the file can still be read, if the text is in
  an instance. The other encodings of the style guide are there: ASCII, UTF-8,
  UTF-16, UTF-32, the parts of ISO 8859, the Windows code pages 1250 to 1258,
  IBM437, IBM866 and Shift_JIS.
- **Places in generated classes.** Only the interpreter knows where a field
  lies in the file.

## Different from the official compiler

- The words of an error are different, the place in the description is the same.
- The warnings can differ. Both warn about names that do not follow the style
  guide, but not always about the same ones.
- An index that is negative is an error. In Python, `items[-1]` is the last
  item, and some descriptions of the library read a wrong item there without
  noticing. An example is `section` in `microsoft_pe.ksy`, for a symbol that
  has no section.
- A cast such as `.as<item>` is checked when it is evaluated. A value of another
  type is an error.

## YAML

A description is a YAML file. The library reads only the part of YAML that
descriptions need, and refuses the rest with the line and the column. It
refuses anchors, tags, several documents in one file, and the same key twice in
one mapping.

[NeoYAML](https://github.com/newapplesho/NeoYAML) was tried first. At its commit
ee7e23c5 it could not read two descriptions of the library, it kept the last of
two equal keys without a word, and it did not tell the line of a value. It also
read `0x10` as a text.
