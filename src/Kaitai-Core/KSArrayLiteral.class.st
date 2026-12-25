"
I am a list between brackets. When all my elements are integers of one byte I stand for a byte array, otherwise for an array.

	KSExpressionParser parse: '[0x50, 0x4b]'    ""evaluates to #[80 75]""
	KSExpressionParser parse: '[1, 300]'        ""evaluates to #(1 300)""
"
Class {
	#name : 'KSArrayLiteral',
	#superclass : 'KSExpression',
	#instVars : [
		'elements'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSArrayLiteral class >> elements: anArray [

	^ self new setElements: anArray
]

{ #category : 'visiting' }
KSArrayLiteral >> acceptGenerator: aGenerator [

	^ aGenerator visitArrayLiteral: self
]

{ #category : 'resolving' }
KSArrayLiteral >> computeTypeIn: aScope [

	| types elementType |
	elements ifEmpty: [ ^ KSExpressionError signal: 'an empty list needs a cast, such as `[].as<bytes>`' ].
	types := elements collect: [ :each | each resolveIn: aScope ].
	(types allSatisfy: [ :each | each isIntegerType and: [ each isByte ] ]) ifTrue: [ ^ KSBytesType new ].
	elementType := types first.
	types allButFirstDo: [ :each |
			| common |
			common := elementType combinedWith: each.
			common isAnyType ifTrue: [
					^ KSExpressionError signal:
						  (String streamContents: [ :stream | stream << 'a list cannot hold ' << elementType label << ' and ' << each label ]) ].
			elementType := common ].
	^ KSArrayType of: elementType
]

{ #category : 'accessing' }
KSArrayLiteral >> elements [

	^ elements
]

{ #category : 'evaluating' }
KSArrayLiteral >> evaluateIn: aStruct [

	| values |
	values := elements collect: [ :each | each evaluateIn: aStruct ].
	^ self isBytes
		  ifTrue: [ KSOperators bytesFrom: values ]
		  ifFalse: [ values ]
]

{ #category : 'testing' }
KSArrayLiteral >> isBytes [

	^ type isBytesType
]

{ #category : 'testing' }
KSArrayLiteral >> isConstant [

	^ elements allSatisfy: [ :each | each isConstant ]
]

{ #category : 'resolving' }
KSArrayLiteral >> resolveIn: aScope castTo: aType [
	"An empty list has no type of its own, and a list of integers can be made a byte array."

	elements ifEmpty: [ ^ type := aType ].
	self resolveIn: aScope.
	(aType isBytesType and: [ elements allSatisfy: [ :each | each type isIntegerType ] ]) ifTrue: [ type := aType ].
	^ type
]

{ #category : 'initialization' }
KSArrayLiteral >> setElements: anArray [

	elements := anArray
]
