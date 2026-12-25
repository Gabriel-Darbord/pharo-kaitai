# Generate classes

`KSDescription` interprets a description. For a program that ships, you can
make Pharo classes from the description instead:

```smalltalk
| png |
png := KSDescription
	fromFile: library / 'image' / 'png.ksy'
	importPaths: { library }.
KSClassGenerator new
	packageName: 'MyProgram-Formats';
	prefix: 'My';
	generate: png
```

This answers the class `MyPng`. It makes one class for each type, also for the
types in imported files. Then:

```smalltalk
image := MyPng fromFile: 'logo.png'.
image ihdr width
```

A field has an accessor in camel case: `color_type` becomes `colorType`. When
the name already means something in Pharo, the accessor ends with `Field`, as in
`classField`. Names that start with `ks` belong to this library, so `ks_key`
becomes `fieldKsKey`. `at:` and `valueAt:` take the names of the description, as
for an interpreted structure.

## Which one to use

| | Interpreter | Generated classes |
| --- | --- | --- |
| Needs in the image | the group `Core`, and the `.ksy` file | the group `Runtime` |
| Speed | slower | faster |
| Fields | `at: 'color_type'` | also `colorType` |
| Knows the place of each field | yes | no |
| Bytes in the inspector | yes | no, only the tree |

Both give the same values and the same errors. To measure them on a large file,
get the real files as in [How the project is checked](checks.md), and evaluate:

```smalltalk
KSBenchmark new report
```

## Generate again

When the description changes, generate again with the same package and prefix.
The generator replaces the methods that it has made, and removes those that it
no longer makes. It does not replace a class that it has not made: it signals
an error. To add methods of your own, write them as extensions in another
package. They are kept.
