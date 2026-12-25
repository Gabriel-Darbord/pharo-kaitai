"
I am an instance with a `value`: an expression, computed when I am asked for.

state is #checking while the type of my expression is being computed, and #checked behind that. An expression that needs me while I am being checked depends on itself.
"
Class {
	#name : 'KSComputedField',
	#superclass : 'KSField',
	#instVars : [
		'expression',
		'condition',
		'enumName',
		'enumSpec',
		'state'
	],
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'checking' }
KSComputedField >> checkIn: aScope [

	condition ifNotNil: [ aScope checkBoolean: condition ].
	self prepareWith: aScope problems
]

{ #category : 'reading' }
KSComputedField >> computeIn: aStruct [

	| value |
	(condition isNil or: [ condition evaluateIn: aStruct ]) ifTrue: [
			value := expression evaluateIn: aStruct.
			(enumSpec isNotNil and: [ value isNotNil ]) ifTrue: [ value := enumSpec enum at: value ] ].
	aStruct ksStore: value for: self
]

{ #category : 'accessing' }
KSComputedField >> condition [

	^ condition
]

{ #category : 'accessing' }
KSComputedField >> enumSpec [

	^ enumSpec
]

{ #category : 'accessing' }
KSComputedField >> expression [

	^ expression
]

{ #category : 'initialization' }
KSComputedField >> expression: anExpression enumName: aTypeName condition: anotherExpression [

	expression := anExpression.
	enumName := aTypeName.
	condition := anotherExpression
]

{ #category : 'testing' }
KSComputedField >> isComputed [

	^ true
]

{ #category : 'testing' }
KSComputedField >> isInstance [

	^ true
]

{ #category : 'checking' }
KSComputedField >> linkIn: aScope [

	enumName ifNotNil: [ aScope report: enumName path during: [ enumSpec := aScope enumNamed: enumName ] ]
]

{ #category : 'accessing' }
KSComputedField >> namePath [

	^ path
]

{ #category : 'checking' }
KSComputedField >> prepareWith: aProblemList [

	| scope |
	state == #checked ifTrue: [ ^ self ].
	state == #checking ifTrue: [
		^ KSExpressionError signal: (String streamContents: [ :stream | stream << 'the type of ' << name << ' depends on itself' ]) ].
	state := #checking.
	scope := KSScope spec: owner problems: aProblemList.
	valueType := scope check: expression.
	enumSpec ifNotNil: [
			(valueType isNil or: [ valueType isIntegerType ]) ifFalse: [
				scope report: enumName path during: [ KSExpressionError signal: 'expected an integer for the enum, found ' , valueType label ] ].
			valueType := KSEnumType for: enumSpec ].
	valueType ifNil: [ valueType := KSAnyType new ].
	state := #checked
]
