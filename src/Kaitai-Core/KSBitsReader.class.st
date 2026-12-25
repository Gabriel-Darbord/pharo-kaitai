"
I read `b1` as a boolean and `b2` and more as integers.
"
Class {
	#name : 'KSBitsReader',
	#superclass : 'KSReader',
	#instVars : [
		'width',
		'isBigEndian',
		'isInteger'
	],
	#category : 'Kaitai-Core-Readers',
	#package : 'Kaitai-Core',
	#tag : 'Readers'
}

{ #category : 'visiting' }
KSBitsReader >> acceptGenerator: aGenerator [

	^ aGenerator visitBitsReader: self
]

{ #category : 'initialization' }
KSBitsReader >> beInteger [
	"A single bit is a boolean, but not when it is the number of a member of an enumeration."

	isInteger := true
]

{ #category : 'accessing' }
KSBitsReader >> isBigEndian [

	^ isBigEndian
]

{ #category : 'testing' }
KSBitsReader >> isInteger [

	^ isInteger
]

{ #category : 'initialization' }
KSBitsReader >> setWidth: anInteger isBigEndian: aBoolean [

	width := anInteger.
	isBigEndian := aBoolean.
	isInteger := width ~= 1
]

{ #category : 'accessing' }
KSBitsReader >> sizeInBits [

	^ width
]

{ #category : 'testing' }
KSBitsReader >> startsAtByte [

	^ false
]

{ #category : 'reading' }
KSBitsReader >> valueIn: aStruct from: aStream [

	| value |
	value := isBigEndian
		         ifTrue: [ aStream readBitsBe: width ]
		         ifFalse: [ aStream readBitsLe: width ].
	^ isInteger
		  ifTrue: [ value ]
		  ifFalse: [ value = 1 ]
]

{ #category : 'accessing' }
KSBitsReader >> valueType [

	^ isInteger
		  ifTrue: [ KSIntegerType new ]
		  ifFalse: [ KSBooleanType new ]
]

{ #category : 'accessing' }
KSBitsReader >> width [

	^ width
]
