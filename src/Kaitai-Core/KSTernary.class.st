"
I choose one of two values.

	KSExpressionParser parse: 'is_wide ? 2 : 1'
"
Class {
	#name : 'KSTernary',
	#superclass : 'KSExpression',
	#instVars : [
		'condition',
		'whenTrue',
		'whenFalse'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSTernary class >> condition: aCondition then: anExpression else: anotherExpression [

	^ self new setCondition: aCondition then: anExpression else: anotherExpression
]

{ #category : 'visiting' }
KSTernary >> acceptGenerator: aGenerator [

	^ aGenerator visitTernary: self
]

{ #category : 'resolving' }
KSTernary >> computeTypeIn: aScope [

	| first second result |
	self
		resolve: condition
		in: aScope
		expecting: [ :each | each isBooleanType ]
		named: 'boolean in front of `?`'.
	first := whenTrue resolveIn: aScope.
	second := whenFalse resolveIn: aScope.
	result := first combinedWith: second.
	(result isAnyType and: [ (first isAnyType or: [ second isAnyType ]) not ]) ifTrue: [
			^ KSExpressionError signal:
				  (String streamContents: [ :stream | stream << '`? :` cannot choose between ' << first label << ' and ' << second label ]) ].
	^ result
]

{ #category : 'accessing' }
KSTernary >> condition [

	^ condition
]

{ #category : 'evaluating' }
KSTernary >> evaluateIn: aStruct [

	^ ((condition evaluateIn: aStruct)
		   ifTrue: [ whenTrue ]
		   ifFalse: [ whenFalse ]) evaluateIn: aStruct
]

{ #category : 'initialization' }
KSTernary >> setCondition: aCondition then: anExpression else: anotherExpression [

	condition := aCondition.
	whenTrue := anExpression.
	whenFalse := anotherExpression
]

{ #category : 'accessing' }
KSTernary >> whenFalse [

	^ whenFalse
]

{ #category : 'accessing' }
KSTernary >> whenTrue [

	^ whenTrue
]
