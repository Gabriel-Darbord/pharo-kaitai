"
I am the type of `true` and `false`, and of fields of one bit.

	KSBooleanType new memberNamed: 'to_i'
"
Class {
	#name : 'KSBooleanType',
	#superclass : 'KSType',
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'comparing' }
KSBooleanType >> canCompare: aType with: anOperator [

	^ aType isBooleanType and: [ #( '==' '!=' ) includes: anOperator ]
]

{ #category : 'casts' }
KSBooleanType >> castSelector [

	^ #castToBoolean:
]

{ #category : 'testing' }
KSBooleanType >> isBooleanType [

	^ true
]

{ #category : 'accessing' }
KSBooleanType >> label [

	^ 'boolean'
]

{ #category : 'members' }
KSBooleanType >> memberNamed: aName [

	aName = 'to_i' ifTrue: [ ^ KSMember operator: #integerFromBoolean: answering: KSIntegerType new ].
	^ nil
]
