"
I say which bytes a field takes: `size` or `size-eos`, `pad-right`, `terminator` with `include`, `consume` and `eos-error`. Without a size, the terminator ends the field.

terminator is a ByteArray, because in UTF-16 it is two bytes long.
"
Class {
	#name : 'KSFrame',
	#superclass : 'Object',
	#instVars : [
		'size',
		'takesRest',
		'padByte',
		'terminator',
		'includesTerminator',
		'consumesTerminator',
		'needsTerminator'
	],
	#category : 'Kaitai-Core-Readers',
	#package : 'Kaitai-Core',
	#tag : 'Readers'
}

{ #category : 'reading' }
KSFrame >> bytesIn: aStruct from: aStream [

	self hasSize ifFalse: [
			^ aStream
				  readBytesUpTo: terminator
				  include: includesTerminator
				  consume: consumesTerminator
				  eosError: needsTerminator ].
	self keepsAll ifTrue: [ ^ aStream readBytes: (self sizeIn: aStruct from: aStream) ].
	^ aStream
		  readBytes: (self sizeIn: aStruct from: aStream)
		  strip: self strippedByte
		  upTo: terminator
		  include: includesTerminator
]

{ #category : 'checking' }
KSFrame >> checkIn: aScope naming: aString [

	size ifNotNil: [ aScope checkInteger: size naming: aString ]
]

{ #category : 'testing' }
KSFrame >> consumesTerminator [

	^ consumesTerminator
]

{ #category : 'testing' }
KSFrame >> hasSize [

	^ size isNotNil or: [ takesRest ]
]

{ #category : 'testing' }
KSFrame >> includesTerminator [

	^ includesTerminator
]

{ #category : 'initialization' }
KSFrame >> initialize [

	super initialize.
	takesRest := false.
	includesTerminator := false.
	consumesTerminator := true.
	needsTerminator := true
]

{ #category : 'testing' }
KSFrame >> keepsAll [
	"Answer whether no byte is taken away at the end."

	^ padByte isNil and: [ terminator isNil ]
]

{ #category : 'testing' }
KSFrame >> needsTerminator [
	"Answer whether it is an error when the stream ends before the terminator."

	^ needsTerminator
]

{ #category : 'accessing' }
KSFrame >> padByte [

	^ padByte
]

{ #category : 'initialization' }
KSFrame >> padByte: anInteger [

	padByte := anInteger
]

{ #category : 'accessing' }
KSFrame >> size [
	"Answer the expression for the number of bytes, or nil."

	^ size
]

{ #category : 'initialization' }
KSFrame >> size: anExpression [

	size := anExpression
]

{ #category : 'reading' }
KSFrame >> sizeIn: aStruct from: aStream [

	takesRest ifFalse: [ ^ KSOperators present: (size evaluateIn: aStruct) ].
	aStream align.
	^ aStream remaining
]

{ #category : 'accessing' }
KSFrame >> sizeInBits [

	^ size ifNotNil: [ size constantValue ifNotNil: [ :bytes | bytes * 8 ] ]
]

{ #category : 'reading' }
KSFrame >> streamIn: aStruct from: aStream [
	"Answer a stream of its own on the bytes, without copying them."

	self hasSize ifFalse: [
			^ aStream
				  substreamUpTo: terminator
				  include: includesTerminator
				  consume: consumesTerminator
				  eosError: needsTerminator ].
	self keepsAll ifTrue: [ ^ aStream substream: (self sizeIn: aStruct from: aStream) ].
	^ aStream
		  substream: (self sizeIn: aStruct from: aStream)
		  strip: self strippedByte
		  upTo: terminator
		  include: includesTerminator
]

{ #category : 'accessing' }
KSFrame >> strippedByte [
	"Answer the byte to take away at the end, or nil. When it is the terminator too, the first one ends the value already."

	(terminator isNotNil and: [ terminator allSatisfy: [ :each | each = padByte ] ]) ifTrue: [ ^ nil ].
	^ padByte
]

{ #category : 'initialization' }
KSFrame >> takeRest [

	takesRest := true
]

{ #category : 'testing' }
KSFrame >> takesRest [
	"Answer whether I go up to the end of the stream."

	^ takesRest
]

{ #category : 'accessing' }
KSFrame >> terminator [

	^ terminator
]

{ #category : 'initialization' }
KSFrame >> terminator: aByteArray include: aBoolean consume: anotherBoolean eosError: oneMoreBoolean [

	terminator := aByteArray.
	includesTerminator := aBoolean.
	consumesTerminator := anotherBoolean.
	needsTerminator := oneMoreBoolean
]
