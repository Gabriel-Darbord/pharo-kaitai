"
I make members of an enumeration from the integers of another reader.
"
Class {
	#name : 'KSEnumReader',
	#superclass : 'KSReader',
	#instVars : [
		'reader',
		'enumName',
		'enumSpec'
	],
	#category : 'Kaitai-Core-Readers',
	#package : 'Kaitai-Core',
	#tag : 'Readers'
}

{ #category : 'visiting' }
KSEnumReader >> acceptGenerator: aGenerator [

	^ aGenerator visitEnumReader: self
]

{ #category : 'checking' }
KSEnumReader >> checkIn: aScope naming: aString [

	reader checkIn: aScope naming: aString.
	reader valueType isIntegerType ifFalse: [
			aScope
				report: enumName path
				during: [ KSExpressionError signal: 'expected an integer for the enum, found ' , reader valueType label ] ]
]

{ #category : 'accessing' }
KSEnumReader >> enumSpec [

	^ enumSpec
]

{ #category : 'checking' }
KSEnumReader >> linkIn: aScope [

	reader linkIn: aScope.
	aScope report: enumName path during: [ enumSpec := aScope enumNamed: enumName ]
]

{ #category : 'accessing' }
KSEnumReader >> reader [

	^ reader
]

{ #category : 'initialization' }
KSEnumReader >> setReader: aReader enumName: aTypeName [

	reader := aReader.
	reader beInteger.
	enumName := aTypeName
]

{ #category : 'accessing' }
KSEnumReader >> sizeInBits [

	^ reader sizeInBits
]

{ #category : 'testing' }
KSEnumReader >> startsAtByte [

	^ reader startsAtByte
]

{ #category : 'reading' }
KSEnumReader >> valueIn: aStruct from: aStream [

	| value |
	value := reader valueIn: aStruct from: aStream.
	^ value isInteger
		  ifTrue: [ enumSpec enum at: value ]
		  ifFalse: [ value ]
]

{ #category : 'accessing' }
KSEnumReader >> valueType [

	^ enumSpec ifNil: [ KSAnyType new ] ifNotNil: [ KSEnumType for: enumSpec ]
]
