"
I write everything a structure has read as text, one line for each value. `scripts/dump_with_python.py` writes the same text with the official Python runtime, so the two can be compared line by line.

```smalltalk
KSValueDump of: (description readFile: file)
```

The lines are:

- `hdr.version = string 89a` is a value. Its kinds are nil, true, false, an integer, float, bytes, string, enum, list, struct and stream. A float is written as the eight bytes of a double. Bytes after the first 32 are written as their length and checksum.
- `hdr._parent = -> top` is a structure that was already written, with the path it has there.
- `hdr.version @ 3..6` is the place of a field in its stream: the first byte, and the byte after the last. Only an interpreted structure knows places.
- `body.size = error` is an instance that cannot be computed. A first line `error` says that the read of the file broke off.
- `...` is the last line when there are more than 100,000 values. Some descriptions have instances that lead to new structures without end.
"
Class {
	#name : 'KSValueDump',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'numberOfLines',
		'paths',
		'whenFull',
		'maximumNumberOfLines'
	],
	#category : 'Kaitai-Conformance-Files',
	#package : 'Kaitai-Conformance',
	#tag : 'Files'
}

{ #category : 'accessing' }
KSValueDump class >> of: aStruct [

	^ self new textOf: aStruct
]

{ #category : 'accessing' }
KSValueDump class >> ofRead: aBlock [
	"Answer the text of the structure that aBlock reads, see #textOfRead:."

	^ self new textOfRead: aBlock
]

{ #category : 'writing' }
KSValueDump >> at: aPath write: aBlock [
	"Write a line whose text aBlock writes."

	numberOfLines = self maximumNumberOfLines ifTrue: [ whenFull value ].
	numberOfLines := numberOfLines + 1.
	stream << aPath << ' = '.
	aBlock value.
	stream lf
]

{ #category : 'writing' }
KSValueDump >> at: aPath writeReferenceTo: aStruct [

	self at: aPath write: [ stream << (aStruct ifNil: [ 'nil' ] ifNotNil: [ '-> ' , (paths at: aStruct ifAbsent: [ '?' ]) ]) ]
]

{ #category : 'writing' }
KSValueDump >> classNameOf: aStruct [
	"Answer the name that the official compiler gives the class of a type."

	^ String streamContents: [ :out | ($_ split: aStruct ksTypeName) do: [ :each | out << each capitalized ] ]
]

{ #category : 'initialization' }
KSValueDump >> initialize [

	super initialize.
	stream := WriteStream on: (String new: 10000).
	numberOfLines := 0.
	maximumNumberOfLines := 100000.
	paths := IdentityDictionary new
]

{ #category : 'writing' }
KSValueDump >> maximumDepth [

	^ 40
]

{ #category : 'accessing' }
KSValueDump >> maximumNumberOfLines [

	^ maximumNumberOfLines
]

{ #category : 'accessing' }
KSValueDump >> maximumNumberOfLines: anInteger [

	maximumNumberOfLines := anInteger
]

{ #category : 'writing' }
KSValueDump >> textOf: aStruct [

	whenFull := [
		            stream
			            << '...';
			            lf.
		            ^ stream contents ].
	self writeStruct: aStruct at: '' depth: 0.
	^ stream contents
]

{ #category : 'accessing' }
KSValueDump >> textOfRead: aBlock [
	"Answer the text of the structure that aBlock reads. When the read breaks off, that is what was read until then."

	^ self textOf: ([ aBlock value ]
			   on: KSReadError
			   do: [ :error |
					   stream
						   << 'error';
						   lf.
					   error topStruct ])
]

{ #category : 'writing' }
KSValueDump >> writeBytes: aByteArray [

	stream << 'bytes '.
	aByteArray size <= 32 ifTrue: [ ^ stream << aByteArray hex ].
	stream print: aByteArray size.
	stream << ' crc '.
	stream print: (CRC crc32FromCollection: aByteArray)
]

{ #category : 'writing' }
KSValueDump >> writeField: aName of: aStruct at: aPrefix depth: anInteger [

	| path value |
	path := aPrefix , aName.
	value := [ aStruct at: aName ]
		         on: KSReadError
		         do: [ :error | ^ self at: path write: [ stream << 'error' ] ].
	self writeValue: value at: path depth: anInteger.
	self writePlace: (aStruct ksSpanOf: aName) at: path
]

{ #category : 'writing' }
KSValueDump >> writeFloat: aFloat [

	stream << 'float '.
	aFloat isNaN ifTrue: [ ^ stream << 'nan' ].
	#( 1 2 ) do: [ :index | stream << ((aFloat basicAt: index) printPaddedWith: $0 to: 8 base: 16) asLowercase ]
]

{ #category : 'writing' }
KSValueDump >> writePlace: aSpan at: aPath [
	"The place of a field that only holds some bits is that of the bytes read until then, as Python tells it."

	aSpan ifNil: [ ^ self ].
	aSpan isComplete ifFalse: [ ^ self ].
	stream << aPath << ' @ '.
	stream print: (aSpan start / 8) ceiling - aSpan offsetOfStream.
	stream << '..'.
	stream print: (aSpan stop / 8) ceiling - aSpan offsetOfStream.
	stream lf
]

{ #category : 'writing' }
KSValueDump >> writeString: aString [

	stream << 'string '.
	aString do: [ :each |
			(each asInteger between: 32 and: 126) & (each ~= $\)
				ifTrue: [ stream << each ]
				ifFalse: [ stream << '\{' << (each asInteger printStringBase: 16) << '}' ] ]
]

{ #category : 'writing' }
KSValueDump >> writeStruct: aStruct at: aPath depth: anInteger [

	| prefix instances |
	(paths includesKey: aStruct) ifTrue: [ ^ self at: aPath writeReferenceTo: aStruct ].
	paths at: aStruct put: (aPath ifEmpty: [ 'top' ]).
	self at: (paths at: aStruct) write: [ stream << 'struct ' << (self classNameOf: aStruct) ].
	anInteger >= self maximumDepth ifTrue: [ ^ self ].
	prefix := aPath ifNotEmpty: [ aPath , '.' ].
	self at: prefix , '_parent' writeReferenceTo: aStruct ksParent.
	self at: prefix , '_root' writeReferenceTo: aStruct ksRoot.
	instances := aStruct ksInstanceNames asSet.
	aStruct ksFieldNames reject: [ :each | instances includes: each ] thenDo: [ :each |
			self
				writeField: each
				of: aStruct
				at: prefix
				depth: anInteger + 1 ].
	instances asArray sort do: [ :each |
			self
				writeField: each
				of: aStruct
				at: prefix
				depth: anInteger + 1 ]
]

{ #category : 'writing' }
KSValueDump >> writeText: aValue [

	aValue isString ifTrue: [ ^ self writeString: aValue ].
	aValue isFloat ifTrue: [ ^ self writeFloat: aValue ].
	(aValue isKindOf: ByteArray) ifTrue: [ ^ self writeBytes: aValue ].
	(aValue isKindOf: KSStream) ifTrue: [ ^ stream << 'stream' ].
	(aValue isKindOf: KSEnumValue) ifFalse: [ ^ stream print: aValue ].
	stream << 'enum '.
	stream print: aValue value.
	stream << ' ' << aValue name
]

{ #category : 'writing' }
KSValueDump >> writeValue: aValue at: aPath depth: anInteger [

	(aValue isKindOf: KSStruct) ifTrue: [ ^ self writeStruct: aValue at: aPath depth: anInteger ].
	(aValue isArray or: [ aValue isKindOf: OrderedCollection ]) ifFalse: [ ^ self at: aPath write: [ self writeText: aValue ] ].
	self at: aPath write: [
			stream << 'list '.
			stream print: aValue size ].
	aValue doWithIndex: [ :each :index |
			self
				writeValue: each
				at: (String streamContents: [ :out |
							 out << aPath << $[.
							 out print: index - 1.
							 out << $] ])
				depth: anInteger ]
]
