"
I am an integer, a float, a text or a boolean written in an expression.

	KSExpressionParser parse: '0x10'    ""a literal with the value 16""
"
Class {
	#name : 'KSLiteral',
	#superclass : 'KSExpression',
	#instVars : [
		'value'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSLiteral class >> value: anObject [

	^ self new setValue: anObject
]

{ #category : 'visiting' }
KSLiteral >> acceptGenerator: aGenerator [

	^ aGenerator visitLiteral: self
]

{ #category : 'resolving' }
KSLiteral >> computeTypeIn: aScope [

	value isInteger ifTrue: [
			^ (value between: 0 and: 255)
				  ifTrue: [ KSIntegerType byte ]
				  ifFalse: [ KSIntegerType new ] ].
	value isFloat ifTrue: [ ^ KSFloatType new ].
	value isString ifTrue: [ ^ KSStringType new ].
	value isCollection ifTrue: [ ^ KSBytesType new ].
	^ KSBooleanType new
]

{ #category : 'evaluating' }
KSLiteral >> evaluateIn: aStruct [

	^ value
]

{ #category : 'testing' }
KSLiteral >> isLiteral [

	^ true
]

{ #category : 'initialization' }
KSLiteral >> setValue: anObject [

	value := anObject
]

{ #category : 'accessing' }
KSLiteral >> value [

	^ value
]
