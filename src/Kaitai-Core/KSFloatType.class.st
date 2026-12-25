"
I am the type of floating point numbers.

	KSFloatType new memberNamed: 'to_i'
"
Class {
	#name : 'KSFloatType',
	#superclass : 'KSType',
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'comparing' }
KSFloatType >> accepts: aType [

	^ aType isNumberType
]

{ #category : 'comparing' }
KSFloatType >> canCompare: aType with: anOperator [

	^ aType isNumberType
]

{ #category : 'casts' }
KSFloatType >> castSelector [

	^ #castToFloat:
]

{ #category : 'combining' }
KSFloatType >> combinedWith: aType [

	^ aType isNumberType
		  ifTrue: [ self ]
		  ifFalse: [ super combinedWith: aType ]
]

{ #category : 'testing' }
KSFloatType >> isNumberType [

	^ true
]

{ #category : 'accessing' }
KSFloatType >> label [

	^ 'float'
]

{ #category : 'members' }
KSFloatType >> memberNamed: aName [

	aName = 'to_i' ifTrue: [ ^ KSMember operator: #truncate: answering: KSIntegerType new ].
	^ nil
]
