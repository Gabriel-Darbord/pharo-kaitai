"
I hold the limits of one read, so that damaged or hostile data ends in an error and not in an endless loop or a full memory.

- maximumDepth: how deep structures and computed fields may be nested.
- maximumEmptyElements: how many elements of repeated fields may be read without a single bit being consumed. Elements that consume data end with the data.
- maximumUnpackedSize: how many bytes all `process: zlib` of the read may produce together.

	| session |
	session := KSReadSession new.
	session maximumUnpackedSize: 1024 * 1024.
	description readStream: (KSStream on: bytes session: session)

One session serves one read, and the computed fields asked for afterwards.
"
Class {
	#name : 'KSReadSession',
	#superclass : 'Object',
	#instVars : [
		'depth',
		'maximumDepth',
		'emptyElements',
		'maximumEmptyElements',
		'unpackedSize',
		'maximumUnpackedSize',
		'recordsPositions',
		'data',
		'current',
		'parentHops'
	],
	#category : 'Kaitai-Runtime-Streams',
	#package : 'Kaitai-Runtime',
	#tag : 'Streams'
}

{ #category : 'counting' }
KSReadSession >> countEmptyElement [
	"An element of a repeated field was read without consuming a bit."

	emptyElements := emptyElements + 1.
	emptyElements > maximumEmptyElements ifTrue: [
			KSLimitError signal: (String streamContents: [ :stream |
					 stream << 'more than ' << maximumEmptyElements printString << ' repeated elements were read without consuming data' ]) ]
]

{ #category : 'counting' }
KSReadSession >> countUnpackedBytes: anInteger [

	unpackedSize := unpackedSize + anInteger.
	unpackedSize > maximumUnpackedSize ifTrue: [
			KSLimitError signal:
				(String streamContents: [ :stream | stream << 'more than ' << maximumUnpackedSize printString << ' bytes were unpacked' ]) ]
]

{ #category : 'nesting' }
KSReadSession >> current [
	"Answer the structure being read, or nil."

	^ current
]

{ #category : 'accessing' }
KSReadSession >> data [
	"Answer the bytes of the whole read."

	^ data
]

{ #category : 'accessing' }
KSReadSession >> data: aByteArray [

	data := aByteArray
]

{ #category : 'accessing' }
KSReadSession >> depth [

	^ depth
]

{ #category : 'nesting' }
KSReadSession >> enter: aStruct [
	"A structure, or one of its computed fields, starts to be read."

	depth := depth + 1.
	depth > maximumDepth ifTrue: [
			KSLimitError signal: (String streamContents: [ :stream |
					 stream << 'structures or computed fields are nested more than ' << maximumDepth printString << ' deep' ]) ].
	current := aStruct
]

{ #category : 'initialization' }
KSReadSession >> initialize [

	super initialize.
	depth := 0.
	emptyElements := 0.
	unpackedSize := 0.
	maximumDepth := 1000.
	maximumEmptyElements := 1000000.
	maximumUnpackedSize := 1024 * 1024 * 1024.
	recordsPositions := true
]

{ #category : 'nesting' }
KSReadSession >> leaveTo: aStruct depth: anInteger [
	"Go back to where the read was before #enter:."

	current := aStruct.
	depth := anInteger
]

{ #category : 'accessing' }
KSReadSession >> maximumDepth [

	^ maximumDepth
]

{ #category : 'accessing' }
KSReadSession >> maximumDepth: anInteger [

	maximumDepth := anInteger
]

{ #category : 'accessing' }
KSReadSession >> maximumEmptyElements [

	^ maximumEmptyElements
]

{ #category : 'accessing' }
KSReadSession >> maximumEmptyElements: anInteger [

	maximumEmptyElements := anInteger
]

{ #category : 'accessing' }
KSReadSession >> maximumUnpackedSize [

	^ maximumUnpackedSize
]

{ #category : 'accessing' }
KSReadSession >> maximumUnpackedSize: anInteger [

	maximumUnpackedSize := anInteger
]

{ #category : 'testing' }
KSReadSession >> noteParentAccess: record [

	| ancestor hops |
	(parentHops isNil or: [ current isNil ]) ifTrue: [ ^ self ].
	ancestor := current.
	hops := 1.
	[ ancestor ~~ record and: [ ancestor isNotNil ] ] whileTrue: [
			hops := hops + 1.
			hops > maximumDepth ifTrue: [ KSLimitError signal: 'parent traversal limit' ].
			ancestor := ancestor ksContextParent ].
	parentHops := parentHops max: hops
]

{ #category : 'testing' }
KSReadSession >> parentDepth [

	^ parentHops ifNil: [ 0 ]
]

{ #category : 'testing' }
KSReadSession >> recordsPositions [
	"Answer whether an interpreted read keeps the place of every field. The inspector needs them."

	^ recordsPositions
]

{ #category : 'accessing' }
KSReadSession >> recordsPositions: aBoolean [

	recordsPositions := aBoolean
]

{ #category : 'testing' }
KSReadSession >> trackParents [
	"Remember the deepest parent reference evaluated during this verification."

	parentHops := 0
]
