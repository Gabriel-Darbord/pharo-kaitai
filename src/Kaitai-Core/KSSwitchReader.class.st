"
I choose another reader by the value of an expression: `switch-on`. When no case matches and there is no default, I answer the missing marker, and the field has no value.
"
Class {
	#name : 'KSSwitchReader',
	#superclass : 'KSReader',
	#instVars : [
		'expression',
		'cases',
		'default',
		'table'
	],
	#category : 'Kaitai-Core-Readers',
	#package : 'Kaitai-Core',
	#tag : 'Readers'
}

{ #category : 'visiting' }
KSSwitchReader >> acceptGenerator: aGenerator [

	^ aGenerator visitSwitchReader: self
]

{ #category : 'initialization' }
KSSwitchReader >> beInteger [

	self readers do: [ :each | each beInteger ]
]

{ #category : 'testing' }
KSSwitchReader >> canMiss [

	^ default isNil
]

{ #category : 'accessing' }
KSSwitchReader >> cases [

	^ cases
]

{ #category : 'checking' }
KSSwitchReader >> checkIn: aScope naming: aString [

	| type |
	type := aScope check: expression.
	cases do: [ :each |
			aScope
				check: each expression
				expecting: [ :found | type isNil or: [ type canCompare: found with: '==' ] ]
				named: 'something to compare with ' , (type ifNil: [ '' ] ifNotNil: [ type label ]) ].
	self readers do: [ :each | each checkIn: aScope naming: aString ].
	aScope problems hasErrors ifFalse: [ self fillTable ]
]

{ #category : 'accessing' }
KSSwitchReader >> default [
	"Answer the reader for a value no case has, or nil."

	^ default
]

{ #category : 'accessing' }
KSSwitchReader >> expression [

	^ expression
]

{ #category : 'checking' }
KSSwitchReader >> fillTable [
	"When all cases are constants, the right one is found in one step."

	(cases allSatisfy: [ :each | each expression isConstant ]) ifFalse: [ ^ self ].
	table := Dictionary new.
	cases do: [ :each | table at: (each expression evaluateIn: nil) ifAbsentPut: [ each reader ] ]
]

{ #category : 'checking' }
KSSwitchReader >> linkIn: aScope [

	self readers do: [ :each | each linkIn: aScope ]
]

{ #category : 'accessing' }
KSSwitchReader >> readers [

	^ (cases collect: [ :each | each reader ] as: Array) , (default ifNil: [ #(  ) ] ifNotNil: [ { default } ])
]

{ #category : 'initialization' }
KSSwitchReader >> setExpression: anExpression cases: aCollection default: aReader [

	expression := anExpression.
	cases := aCollection.
	default := aReader
]

{ #category : 'testing' }
KSSwitchReader >> startsAtByte [

	^ false
]

{ #category : 'reading' }
KSSwitchReader >> valueIn: aStruct from: aStream [

	| value reader |
	value := expression evaluateIn: aStruct.
	reader := table
		          ifNotNil: [ table at: value ifAbsent: [ default ] ]
		          ifNil: [
		          cases
			          detect: [ :each | value = (each expression evaluateIn: aStruct) ]
			          ifFound: [ :case | case reader ]
			          ifNone: [ default ] ].
	^ reader ifNil: [ KSReader missing ] ifNotNil: [
			  reader startsAtByte ifTrue: [ aStream align ].
			  reader valueIn: aStruct from: aStream ]
]

{ #category : 'accessing' }
KSSwitchReader >> valueType [

	| types |
	types := self readers collect: [ :each | each valueType ].
	types ifEmpty: [ ^ KSAnyType new ].
	^ types allButFirst inject: types first into: [ :result :each | result combinedWith: each ]
]
