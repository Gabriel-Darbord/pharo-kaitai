"
I am an instance that is read from the data when it is asked for: at a position, or where the stream is when the description gives none.
"
Class {
	#name : 'KSPlacedField',
	#superclass : 'KSDataField',
	#instVars : [
		'position',
		'ioExpression'
	],
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'checking' }
KSPlacedField >> checkIn: aScope [

	super checkIn: aScope.
	position ifNotNil: [ aScope checkInteger: position ].
	ioExpression ifNotNil: [
		aScope check: ioExpression expecting: [ :type | type isStreamType ] named: 'a stream such as `_root._io`' ]
]

{ #category : 'reading' }
KSPlacedField >> computeIn: aStruct [
	"Read my value where it lies. A position puts the stream back afterwards; without one, I am read where the stream is, and move it."

	| stream |
	condition ifNotNil: [ (condition evaluateIn: aStruct) ifFalse: [ ^ aStruct ksStore: nil for: self ] ].
	stream := ioExpression ifNil: [ aStruct ksStream ] ifNotNil: [ KSOperators present: (ioExpression evaluateIn: aStruct) ].
	aStruct
		ksInstance: name
		on: stream
		at: (position ifNotNil: [ KSOperators present: (position evaluateIn: aStruct) ])
		do: [
				aStruct ksRecordsPositions ifTrue: [
						reader startsAtByte ifTrue: [ stream align ].
						aStruct ksStartOf: self on: stream ].
				self readValueIn: aStruct from: stream ]
]

{ #category : 'accessing' }
KSPlacedField >> ioExpression [

	^ ioExpression
]

{ #category : 'testing' }
KSPlacedField >> isInstance [

	^ true
]

{ #category : 'accessing' }
KSPlacedField >> namePath [

	^ path
]

{ #category : 'accessing' }
KSPlacedField >> position [

	^ position
]

{ #category : 'initialization' }
KSPlacedField >> position: anExpression io: anotherExpression [

	position := anExpression.
	ioExpression := anotherExpression
]
