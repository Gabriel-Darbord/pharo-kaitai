"
I read integers and floats of a fixed size. isBigEndian is nil when the data decides the byte order.
"
Class {
	#name : 'KSNumberReader',
	#superclass : 'KSReader',
	#instVars : [
		'valueType',
		'size',
		'isBigEndian',
		'selectorBe',
		'selectorLe'
	],
	#category : 'Kaitai-Core-Readers',
	#package : 'Kaitai-Core',
	#tag : 'Readers'
}

{ #category : 'visiting' }
KSNumberReader >> acceptGenerator: aGenerator [

	^ aGenerator visitNumberReader: self
]

{ #category : 'accessing' }
KSNumberReader >> isBigEndian [
	"Answer nil when the data decides the byte order."

	^ isBigEndian
]

{ #category : 'accessing' }
KSNumberReader >> selectorBe [

	^ selectorBe
]

{ #category : 'accessing' }
KSNumberReader >> selectorLe [

	^ selectorLe
]

{ #category : 'initialization' }
KSNumberReader >> setTypeName: aTypeName isBigEndian: aBoolean [

	| name |
	valueType := aTypeName builtInType.
	size := aTypeName byteSize.
	isBigEndian := aBoolean.
	name := 'read' , (aTypeName simpleName first: 2) asUppercase.
	selectorBe := size = 1
		              ifTrue: [ name asSymbol ]
		              ifFalse: [ (name , 'be') asSymbol ].
	selectorLe := size = 1
		              ifTrue: [ name asSymbol ]
		              ifFalse: [ (name , 'le') asSymbol ]
]

{ #category : 'accessing' }
KSNumberReader >> sizeInBits [

	^ size * 8
]

{ #category : 'reading' }
KSNumberReader >> valueIn: aStruct from: aStream [

	^ aStream perform: ((isBigEndian ifNil: [ aStruct ksIsLittleEndian not ])
			   ifTrue: [ selectorBe ]
			   ifFalse: [ selectorLe ])
]

{ #category : 'accessing' }
KSNumberReader >> valueType [

	^ valueType
]
