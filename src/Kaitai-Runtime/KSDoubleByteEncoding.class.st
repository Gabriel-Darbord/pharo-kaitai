"
I read ASCII and pairs of bytes. My subclasses select the pairs from Encoding-Core that the Python runtime accepts. Both directions fit in 16 bits. Zero marks an unused entry.
"
Class {
	#name : 'KSDoubleByteEncoding',
	#superclass : 'KSEncoding',
	#instVars : [
		'characters',
		'pairs'
	],
	#category : 'Kaitai-Runtime-Encodings',
	#package : 'Kaitai-Runtime',
	#tag : 'Encodings'
}

{ #category : 'decoding' }
KSDoubleByteEncoding >> decode: bytes [

	| input |
	(self isAscii: bytes) ifTrue: [ ^ self plain: bytes ].
	input := bytes readStream.
	^ String streamContents: [ :out | [ input atEnd ] whileFalse: [ out nextPut: (self nextCharacterFrom: input) ] ]
]

{ #category : 'encoding' }
KSDoubleByteEncoding >> encode: text [

	^ ByteArray streamContents: [ :out | text do: [ :each | self writeCode: each asInteger on: out ] ]
]

{ #category : 'initialization' }
KSDoubleByteEncoding >> initializePairs [

	self subclassResponsibility
]

{ #category : 'initialization' }
KSDoubleByteEncoding >> map: pair to: code [

	characters at: pair - 16r8000 + 1 put: code
]

{ #category : 'decoding' }
KSDoubleByteEncoding >> nextCharacterFrom: input [

	| lead index pair code |
	lead := input next.
	lead < 128 ifTrue: [ ^ lead asCharacter ].
	index := input position.
	input atEnd ifTrue: [ ^ self failAt: index ].
	pair := lead * 256 + input next.
	code := characters at: pair - 16r8000 + 1.
	code = 0 ifTrue: [ ^ self unmappedPair: pair from: input at: index ].
	^ code asCharacter
]

{ #category : 'initialization' }
KSDoubleByteEncoding >> setName: aString [
	"For each duplicate in Big5 the Python writer uses the higher pair."

	super setName: aString.
	characters := DoubleByteArray new: 16r8000.
	self initializePairs.
	pairs := DoubleByteArray new: 16r10000.
	characters withIndexDo: [ :code :index | code > 0 ifTrue: [ pairs at: code + 1 put: index - 1 + 16r8000 ] ]
]

{ #category : 'decoding' }
KSDoubleByteEncoding >> unmappedPair: pair from: input at: index [

	^ self failAt: index
]

{ #category : 'encoding' }
KSDoubleByteEncoding >> writeCode: code on: out [

	| pair |
	code < 128 ifTrue: [ ^ out nextPut: code ].
	pair := pairs at: code + 1 ifAbsent: [ 0 ].
	pair = 0 ifTrue: [ ^ self writeUnmapped: code on: out ].
	out
		nextPut: pair // 256;
		nextPut: (pair bitAnd: 255)
]

{ #category : 'encoding' }
KSDoubleByteEncoding >> writeUnmapped: code on: out [

	self error: 'unrepresentable character in ' , name
]
