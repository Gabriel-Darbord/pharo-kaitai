"
I am `-`, `~` or `not` in front of a value.

	KSExpressionParser parse: 'not is_last'
"
Class {
	#name : 'KSUnary',
	#superclass : 'KSExpression',
	#instVars : [
		'operator',
		'operand'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSUnary class >> operator: aString operand: anExpression [

	^ self new setOperator: aString operand: anExpression
]

{ #category : 'visiting' }
KSUnary >> acceptGenerator: aGenerator [

	^ aGenerator visitUnary: self
]

{ #category : 'resolving' }
KSUnary >> computeTypeIn: aScope [

	operator = 'not' ifTrue: [
			^ self
				  resolve: operand
				  in: aScope
				  expecting: [ :each | each isBooleanType ]
				  named: 'boolean behind `not`' ].
	self
		resolve: operand
		in: aScope
		expecting: [ :each | each isIntegerType or: [ operator = '-' and: [ each isNumberType ] ] ]
		named: (String streamContents: [ :stream | stream << 'number behind `' << operator << '`' ]).
	^ operand type class new
]

{ #category : 'evaluating' }
KSUnary >> evaluateIn: aStruct [

	^ (operand evaluateIn: aStruct) perform: self selector
]

{ #category : 'testing' }
KSUnary >> isConstant [

	^ operand isConstant
]

{ #category : 'accessing' }
KSUnary >> operand [

	^ operand
]

{ #category : 'accessing' }
KSUnary >> selector [

	operator = '-' ifTrue: [ ^ #negated ].
	operator = '~' ifTrue: [ ^ #bitInvert ].
	^ #not
]

{ #category : 'initialization' }
KSUnary >> setOperator: aString operand: anExpression [

	operator := aString.
	operand := anExpression
]
