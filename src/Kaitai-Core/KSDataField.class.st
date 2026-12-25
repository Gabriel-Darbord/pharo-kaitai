"
I am a field that is read from the data, one of `seq`. My reader answers one value, my repetition asks it for several, and my rules check each.

	field readIn: aStruct from: aStream
"
Class {
	#name : 'KSDataField',
	#superclass : 'KSField',
	#instVars : [
		'reader',
		'condition',
		'repetition',
		'rules'
	],
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'reading' }
KSDataField >> check: aValue in: aStruct [

	| item |
	item := aStruct ksItem.
	aStruct ksItem: aValue.
	rules do: [ :each | each check: aValue in: aStruct ].
	aStruct ksItem: item
]

{ #category : 'checking' }
KSDataField >> checkIn: aScope [

	| itemScope |
	itemScope := aScope withItemType: reader valueType.
	condition ifNotNil: [ aScope checkBoolean: condition ].
	reader checkIn: aScope naming: 'len_' , (name ifNil: [ '' ]).
	repetition ifNotNil: [ repetition checkIn: itemScope naming: 'num_' , (name ifNil: [ '' ]) ].
	rules do: [ :each | each checkIn: itemScope ]
]

{ #category : 'accessing' }
KSDataField >> condition [

	^ condition
]

{ #category : 'initialization' }
KSDataField >> condition: anExpression [

	condition := anExpression
]

{ #category : 'initialization' }
KSDataField >> initialize [

	super initialize.
	rules := #(  )
]

{ #category : 'checking' }
KSDataField >> linkIn: aScope [

	reader linkIn: aScope
]

{ #category : 'reading' }
KSDataField >> readElement: anInteger to: values in: aStruct from: aStream [
	"Read one more element and answer it. anInteger counts from 0."

	| value start |
	aStruct ksIndex: anInteger.
	start := aStream bitOffset.
	value := reader valueIn: aStruct from: aStream.
	value == KSReader missing
		ifTrue: [ value := nil ]
		ifFalse: [ values add: value ].
	aStream bitOffset = start ifTrue: [ aStream session countEmptyElement ].
	aStruct ksRecordsPositions ifTrue: [ aStruct ksEndOfElementOf: self on: aStream ].
	rules ifNotEmpty: [ self check: value in: aStruct ].
	^ value
]

{ #category : 'reading' }
KSDataField >> readIn: aStruct from: aStream [
	"Read my value from the current place of a stream, and store it."

	condition ifNotNil: [ (condition evaluateIn: aStruct) ifFalse: [ ^ aStruct ksStore: nil for: self ] ].
	aStruct ksRecordsPositions ifTrue: [
			reader startsAtByte ifTrue: [ aStream align ].
			aStruct ksStartOf: self on: aStream ].
	self readValueIn: aStruct from: aStream
]

{ #category : 'reading' }
KSDataField >> readValueIn: aStruct from: aStream [

	| value |
	repetition ifNotNil: [ ^ self readValuesIn: aStruct from: aStream ].
	value := reader valueIn: aStruct from: aStream.
	value == KSReader missing ifTrue: [ value := nil ].
	aStruct ksStore: value for: self.
	aStruct ksRecordsPositions ifTrue: [ aStruct ksEndOf: self on: aStream ].
	rules ifNotEmpty: [ self check: value in: aStruct ]
]

{ #category : 'reading' }
KSDataField >> readValuesIn: aStruct from: aStream [
	"The array can be seen by expressions while it fills."

	| values |
	values := OrderedCollection new.
	aStruct ksStore: values for: self.
	repetition readElementsOf: self in: aStruct from: aStream.
	aStruct ksIndex: nil.
	aStruct ksStore: values asArray for: self.
	aStruct ksRecordsPositions ifTrue: [ aStruct ksEndOf: self on: aStream ]
]

{ #category : 'accessing' }
KSDataField >> reader [

	^ reader
]

{ #category : 'initialization' }
KSDataField >> reader: aReader [

	reader := aReader
]

{ #category : 'accessing' }
KSDataField >> repetition [

	^ repetition
]

{ #category : 'initialization' }
KSDataField >> repetition: aRepetition [

	repetition := aRepetition
]

{ #category : 'accessing' }
KSDataField >> rules [

	^ rules
]

{ #category : 'initialization' }
KSDataField >> rules: aCollection [

	rules := aCollection
]

{ #category : 'accessing' }
KSDataField >> sizeInBits [
	"A condition changes nothing, as with the official compiler: the size is the one of a structure where the field is there."

	repetition ifNil: [ ^ reader sizeInBits ].
	^ repetition constantCount ifNotNil: [ :count | reader sizeInBits ifNotNil: [ :size | count * size ] ]
]

{ #category : 'testing' }
KSDataField >> startsAtByte [

	^ reader startsAtByte
]

{ #category : 'accessing' }
KSDataField >> valueType [

	^ valueType ifNil: [ valueType := repetition ifNil: [ reader valueType ] ifNotNil: [ KSArrayType of: reader valueType ] ]
]
