"
I am an instance that is read from the data at a position, when it is asked for.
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
	"Read my value where it lies, and put the stream back."

	| stream |
	condition ifNotNil: [ (condition evaluateIn: aStruct) ifFalse: [ ^ aStruct ksStore: nil for: self ] ].
	stream := ioExpression ifNil: [ aStruct ksStream ] ifNotNil: [ KSOperators present: (ioExpression evaluateIn: aStruct) ].
	aStruct
		ksInstance: name
		on: stream
		at: (position ifNotNil: [ KSOperators present: (position evaluateIn: aStruct) ])
		do: [
				aStruct ksRecordsPositions
					ifFalse: [ self readValueIn: aStruct from: stream ]
					ifTrue: [
							reader startsAtByte ifTrue: [ stream align ].
							aStruct ksStartOf: self on: stream.
							self readValueIn: aStruct from: stream.
							aStruct ksEndOf: self on: stream ] ]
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
