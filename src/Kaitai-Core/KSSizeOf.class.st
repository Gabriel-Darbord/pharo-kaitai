"
I am the size of a type, in bytes or in bits. Only a type whose size does not depend on the data has one.

	KSExpressionParser parse: 'sizeof<header>'
	KSExpressionParser parse: 'bitsizeof<b3>'
"
Class {
	#name : 'KSSizeOf',
	#superclass : 'KSExpression',
	#instVars : [
		'typeName',
		'isInBits',
		'value'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSSizeOf class >> typeName: aTypeName isInBits: aBoolean [

	^ self new setTypeName: aTypeName isInBits: aBoolean
]

{ #category : 'visiting' }
KSSizeOf >> acceptGenerator: aGenerator [

	^ aGenerator visitLiteral: self
]

{ #category : 'resolving' }
KSSizeOf >> computeTypeIn: aScope [

	| size |
	size := aScope sizeInBitsOf: typeName.
	size ifNil: [
			^ KSExpressionError signal:
				  (String streamContents: [ :stream | stream << 'the size of ' << typeName printString << ' depends on the data' ]) ].
	value := isInBits
		         ifTrue: [ size ]
		         ifFalse: [ size + 7 // 8 ].
	^ KSIntegerType new
]

{ #category : 'evaluating' }
KSSizeOf >> evaluateIn: aStruct [

	^ value
]

{ #category : 'initialization' }
KSSizeOf >> setTypeName: aTypeName isInBits: aBoolean [

	typeName := aTypeName.
	isInBits := aBoolean
]

{ #category : 'accessing' }
KSSizeOf >> value [
	"Answer the size, which is known since #resolveIn:."

	^ value
]
