"
I am an attribute or a method of a value, with a point between them.

	KSExpressionParser parse: 'header.version'
	KSExpressionParser parse: 'name.substring(0, 4)'

The type of my receiver decides what the name means. `access` holds the answer: a KSField of a structure, or a KSMember.
"
Class {
	#name : 'KSSend',
	#superclass : 'KSExpression',
	#instVars : [
		'receiver',
		'name',
		'arguments',
		'access'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSSend class >> receiver: anExpression name: aString arguments: anArray [

	^ self new setReceiver: anExpression name: aString arguments: anArray
]

{ #category : 'visiting' }
KSSend >> acceptGenerator: aGenerator [

	^ aGenerator visitSend: self
]

{ #category : 'accessing' }
KSSend >> access [
	"Answer the KSField or KSMember of my receiver I stand for, or a literal for `_sizeof`."

	^ access
]

{ #category : 'accessing' }
KSSend >> arguments [

	^ arguments
]

{ #category : 'resolving' }
KSSend >> computeTypeIn: aScope [

	| receiverType |
	receiverType := receiver resolveIn: aScope.
	name = '_sizeof' ifTrue: [
			access := KSLiteral value: (self sizeOf: receiver).
			^ KSIntegerType new ].
	access := receiverType memberNamed: name.
	access ifNil: [
		^ KSExpressionError signal:
			  (String streamContents: [ :stream | stream << receiverType label << ' has no ' << name printString ]) ].
	aScope noteUseOf: access.
	arguments := access resolveArguments: arguments in: aScope.
	^ access valueType
]

{ #category : 'evaluating' }
KSSend >> evaluateIn: aStruct [

	| value |
	access isLiteral ifTrue: [ ^ access value ].
	value := receiver evaluateIn: aStruct.
	^ arguments isEmpty
		  ifTrue: [ access valueFor: value ]
		  ifFalse: [ access valueFor: value arguments: (arguments collect: [ :each | each evaluateIn: aStruct ]) ]
]

{ #category : 'accessing' }
KSSend >> receiver [

	^ receiver
]

{ #category : 'resolving' }
KSSend >> resolveIn: aScope castTo: aType [
	"The cast tells the type of a field when the structure is of an unknown type."

	| receiverType |
	receiverType := receiver resolveIn: aScope.
	(receiverType isStructType and: [ receiverType spec isNil and: [ (receiverType memberNamed: name) isNil ] ]) ifFalse: [
		^ super resolveIn: aScope castTo: aType ].
	access := KSOpaqueMember name: name type: aType.
	^ type := aType
]

{ #category : 'initialization' }
KSSend >> setReceiver: anExpression name: aString arguments: anArray [

	receiver := anExpression.
	name := aString.
	arguments := anArray
]

{ #category : 'accessing' }
KSSend >> sizeInBits [

	^ access sizeInBits
]

{ #category : 'resolving' }
KSSend >> sizeOf: anExpression [

	| size |
	size := anExpression sizeInBits.
	size ifNil: [ ^ KSExpressionError signal: 'the size of this value depends on the data' ].
	^ size + 7 // 8
]
