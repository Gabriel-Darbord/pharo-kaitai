# A first description

A description says which fields a file has, one after the other. The official
[user guide](https://doc.kaitai.io/user_guide.html) explains the whole
language. This page shows how to work with a description in Pharo.

## Load it

```smalltalk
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
instances:
  first_name:
    value: items[0].name
'
```

- `meta` has the name of the format, and the order of the bytes in numbers.
- `seq` has the fields, in the order they have in the file.
- `types` has the structures that a field can use as its type.
- `instances` has fields that are computed, or that lie at another place in the
  file. They are read when you ask for them.

To load a file, use `KSDescription fromFile: 'parcel.ksy'`.

## Read data

A description reads a file, some bytes, or a stream:

```smalltalk
parcel := description readBytes: #[ 80 65 82 2 0 3 98 111 120 3 99 97 110 ].
"or"
parcel := description readFile: 'box.parcel'
```

## Ask for the fields

The names are the ones of the description.

```smalltalk
parcel at: 'num_items'.                "2"
parcel at: 'first_name'.               "'box'"
parcel valueAt: 'items[1].name'.       "'can'"
parcel ksFieldNames                    "#('magic' 'num_items' 'items' 'first_name')"
```

`valueAt:` takes a path. You can also evaluate any expression of the language:

```smalltalk
description evaluate: 'items[0].len_name + 1' in: parcel    "4"
```

The values are Pharo objects:

| In the description | In Pharo |
| --- | --- |
| a whole number | an integer |
| `f4`, `f8` | a float |
| `b1`, a comparison | a boolean |
| `str`, `strz` | a string |
| `contents`, a field with a `size` and no type | a byte array |
| a field with `enum` | a `KSEnumValue`, which has a `name` and a `value` |
| a field with `repeat` | an array |
| a structure | a `KSStruct` |
| a field whose `if` is false | `nil` |

A number that is no member of its enumeration stays an integer.

## When the description has a mistake

The description is not loaded, and the error names the place. Here the name of
a type is wrong:

```smalltalk
KSDescription fromString: 'meta:
  id: parcel
  endian: le
seq:
  - id: num_items
    type: u2
  - id: items
    type: itm
    repeat: expr
    repeat-expr: num_items
'
```

> /seq/1/type: error: there is no type 'itm' seen from parcel

`KSDescriptionError>>problems` has all the mistakes that were found.
`KSDescription>>warnings` has what works, but does not follow the style guide.
