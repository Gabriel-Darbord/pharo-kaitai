"
I choose the byte order of a type from the data: `meta/endian` with `switch-on` and `cases`. Every case is an expression and the byte order for it, #le or #be.
"
Class {
	#name : 'KSEndianSwitch',
	#superclass : 'Object',
	#instVars : [
		'expression',
		'cases'
	],
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
KSEndianSwitch class >> expression: anExpression cases: associations [

	^ self new setExpression: anExpression cases: associations
]

{ #category : 'accessing' }
KSEndianSwitch >> cases [
	"Answer associations from an expression, nil for `_`, to #le or #be."

	^ cases
]

{ #category : 'checking' }
KSEndianSwitch >> checkIn: aScope [

	| type |
	type := aScope check: expression.
	cases do: [ :each |
			each key ifNotNil: [ :key |
					aScope
						check: key
						expecting: [ :found | type isNil or: [ type canCompare: found with: '==' ] ]
						named: 'something to compare with ' , (type ifNil: [ '' ] ifNotNil: [ type label ]) ] ]
]

{ #category : 'accessing' }
KSEndianSwitch >> expression [

	^ expression
]

{ #category : 'reading' }
KSEndianSwitch >> isLittleIn: aStruct [
	"Answer whether the low byte comes first, or nil when no case matches."

	| value |
	value := expression evaluateIn: aStruct.
	cases do: [ :each | (each key isNil or: [ value = (each key evaluateIn: aStruct) ]) ifTrue: [ ^ each value == #le ] ].
	^ nil
]

{ #category : 'initialization' }
KSEndianSwitch >> setExpression: anExpression cases: associations [

	expression := anExpression.
	cases := associations
]
