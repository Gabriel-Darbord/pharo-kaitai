"
I am an operation on two numbers, or `+` between two texts.

	KSExpressionParser parse: 'len - 4'

My subclasses compare values and combine booleans.
"
Class {
	#name : 'KSBinary',
	#superclass : 'KSExpression',
	#instVars : [
		'operator',
		'left',
		'right',
		'selector'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSBinary class >> operator: aString left: anExpression right: anotherExpression [

	^ self new setOperator: aString left: anExpression right: anotherExpression
]

{ #category : 'visiting' }
KSBinary >> acceptGenerator: aGenerator [

	^ aGenerator visitBinary: self
]

{ #category : 'resolving' }
KSBinary >> computeBitsTypeOf: leftType with: rightType [

	(leftType isIntegerType and: [ rightType isIntegerType ]) ifFalse: [
		^ KSExpressionError signal: (String streamContents: [ :stream | stream << '`' << operator << '` works with integers only' ]) ].
	#( '&' #bitAnd: '|' #bitOr: '^' #bitXor: '<<' #shiftLeft:by: '>>' #shiftRight:by: ) pairsDo: [ :each :message |
		each = operator ifTrue: [ selector := message ] ].
	^ KSIntegerType new
]

{ #category : 'resolving' }
KSBinary >> computeTypeIn: aScope [

	| leftType rightType |
	leftType := left resolveIn: aScope.
	rightType := right resolveIn: aScope.
	(operator = '+' and: [ leftType isStringType and: [ rightType isStringType ] ]) ifTrue: [
			selector := #concatenate:with:.
			^ leftType ].
	(leftType isNumberType and: [ rightType isNumberType ]) ifFalse: [
			^ KSExpressionError signal: (String streamContents: [ :stream |
					   stream << '`' << operator << '` does not work with ' << leftType label << ' and ' << rightType label ]) ].
	#( '+' #+ '-' #- '*' #* '/' #divide:by: '%' #modulo:by: ) pairsDo: [ :each :message |
			each = operator ifTrue: [
					| result |
					result := KSIntegerType new combinedWith: (leftType combinedWith: rightType).
					selector := (operator = '/' and: [ result isIntegerType not ])
						            ifTrue: [ #divideFloat:by: ]
						            ifFalse: [ message ].
					^ result ] ].
	^ self computeBitsTypeOf: leftType with: rightType
]

{ #category : 'evaluating' }
KSBinary >> evaluateIn: aStruct [

	| a b |
	a := left evaluateIn: aStruct.
	b := right evaluateIn: aStruct.
	^ self isOperator
		  ifTrue: [ KSOperators perform: selector with: a with: b ]
		  ifFalse: [ a perform: selector with: b ]
]

{ #category : 'testing' }
KSBinary >> isConstant [

	^ left isConstant and: [ right isConstant ]
]

{ #category : 'testing' }
KSBinary >> isOperator [

	^ selector numArgs = 2
]

{ #category : 'accessing' }
KSBinary >> left [

	^ left
]

{ #category : 'accessing' }
KSBinary >> operator [

	^ operator
]

{ #category : 'accessing' }
KSBinary >> right [

	^ right
]

{ #category : 'accessing' }
KSBinary >> selector [
	"Answer the message that computes me: one of KSOperators when it has two arguments, otherwise one to my left side."

	^ selector
]

{ #category : 'initialization' }
KSBinary >> setOperator: aString left: anExpression right: anotherExpression [

	operator := aString.
	left := anExpression.
	right := anotherExpression
]
