# The fields beside the bytes, in the inspector

Inspect a structure, and choose the page `Fields`:

![The inspector shows a GIF file: the tree of its fields is on the left, the bytes are on the right, and the bytes of the selected field are marked.](images/inspector.png)

- The tree has every field with its value and its place: the offset of its
  first byte, and its size.
- Select a field, and its bytes are marked.
- Click a byte, and the field that has this byte is selected.
- The arrows below the bytes go to the page before and to the page after.

A field in a substream that a `process` has unpacked has its bytes there, and
not in the file. When you select it, the page shows the unpacked bytes.

An instance is computed when the tree shows it. If this fails, the tree shows
the error in the place of the value.

To open the same view in a window of its own:

```smalltalk
(KSStructPresenter on: parcel) open
```

A program can ask for a place too. Offsets start at 0:

```smalltalk
(parcel ksSpanOf: 'items') firstByte
```

Only the interpreter knows the places. For a structure of a generated class,
the page shows the tree alone.

Choose **Write preview** on the top-level record after an edit. It checks the
record and shows changed fields and byte offsets with their old and new values
in hexadecimal. When a condition selects a different field, the preview
lists the old and new fields even if their bytes are identical. It also
lists a repetition whose count changed, even if it occupies bytes that
already held the new values.
A missing byte appears as `--`. The preview shows up to 256
field names and 256 byte changes. It also works on generated records. If the
check fails, the preview shows the error. It never writes a file.
