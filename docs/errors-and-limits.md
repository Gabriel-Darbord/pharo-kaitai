# Errors, and data you do not trust

## Errors

All errors of the library are subclasses of `KSError`.

- `KSDescriptionError`: a description has mistakes. `problems` answers them, and
  each has a `path` in the file, such as `/seq/1/type`.
- `KSReadError`: the data does not fit its description. Its subclasses say why.
  Examples are `KSEndOfStreamError` when the data is too short,
  `KSValidationError` when a value is not allowed, `KSProcessError` when bytes
  cannot be unpacked, and `KSLimitError` when a limit is reached.

A `KSReadError` tells the field and the offset:

```smalltalk
[ description readBytes: #[ 80 65 82 2 0 3 98 111 120 3 99 97 ] ]
	on: KSReadError
	do: [ :error | error path -> error offset ]    "'items[1].name' -> 10"
```

- The offset is where the reader stood. When a value was read but is not
  allowed, this is the end of the value.
- In data that a `process` has unpacked, the offset counts from the start of
  that data, and `isUnpacked` answers `true`.
- `topStruct` answers the structure with all that was read before the error.

A lazy instance is read when you ask for it, so it can signal an error then.

## A description from a stranger

A description can only do what its language can say. It cannot name a Pharo
class or a message. It reaches:

- the subclasses of `KSProcess` that have a `processName`,
- the subclasses of `KSStruct` that have a `ksyId`, and only if the description
  says `ks-opaque-types: true`,
- files whose name ends with `.ksy`, through its imports.

The generator writes no text of a description as code. A text from the
description only becomes a literal, a comment, or a name that was checked.

## Data from a stranger

A small file can ask for endless work. Each read has limits, and a read that
goes over one of them ends in a `KSLimitError`:

| Limit | What it counts |
| --- | --- |
| `maximumDepth` | structures and computed fields inside each other |
| `maximumEmptyElements` | elements of repeated fields that take no data |
| `maximumUnpackedSize` | bytes that `process: zlib` makes, for the whole read |

To change a limit, make the stream with a session of your own:

```smalltalk
| session |
session := KSReadSession new.
session maximumUnpackedSize: 10 * 1024 * 1024.
description readStream: (KSStream on: bytes session: session)
```

Use a new session for each read.
