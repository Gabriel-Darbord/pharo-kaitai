# Your own `process` routines and types

A description can name something that is written in the language of the program.
There are two such things, and a description only reaches the classes that you
wrote for them.

## A routine for `process`

A `process` changes the bytes of a field before they are read. The routines
`xor`, `rol`, `ror` and `zlib` are there. For any other, make a subclass of
`KSProcess`:

```smalltalk
KSProcess << #MyAddProcess
	package: 'MyProgram-Formats'

MyAddProcess class >> processName

	^ 'add_to_bytes'

MyAddProcess >> decode: aByteArray

	| amount |
	amount := arguments first.
	^ aByteArray collect: [ :byte | byte + amount \\ 256 ]
```

`arguments` has the values between the parentheses of the description:

```yaml
seq:
  - id: amount
    type: u1
  - id: text
    size-eos: true
    process: add_to_bytes(amount)
```

When the bytes cannot be decoded, signal a `KSProcessError` with a message.
The reader adds the path of the field.

## A type written in Pharo

A description that says `ks-opaque-types: true` can use a type that it does not
describe. Make a subclass of `KSStruct` for it. This one reads a number of
variable length:

```smalltalk
KSStruct << #MyVarint
	slots: { #value };
	package: 'MyProgram-Formats'

MyVarint class >> ksyId

	^ 'varint'

MyVarint class >> ksFields
	"The names of the fields, each with its accessor."

	^ #( 'value' #value )

MyVarint >> value

	^ value

MyVarint >> ksReadFields

	| byte shift |
	ksField := 'value'.
	value := 0.
	shift := 0.
	[
	byte := ksStream readU1.
	value := value + ((byte bitAnd: 127) bitShift: shift).
	shift := shift + 7.
	byte >= 128 ] whileTrue
```

```yaml
meta:
  id: message
  ks-opaque-types: true
seq:
  - id: len
    type: varint
  - id: body
    size: len.value.as<u4>
```

- `ksStream` is the `KSStream` to read from.
- Set `ksField` to the name of a field before you read it. An error uses it to
  tell the path.
- The description does not know the types of these fields, so an expression has
  to say them, as `.as<u4>` does here.
