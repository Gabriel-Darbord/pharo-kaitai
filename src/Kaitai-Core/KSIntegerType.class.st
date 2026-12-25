"
I am the type of integers. I know whether one fits in a byte for sure, because a list of such integers is a byte array.

	KSIntegerType byte
	KSIntegerType new
"
Class {
	#name : 'KSIntegerType',
	#superclass : 'KSType',
	#instVars : [
		'isByte'
	],
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
KSIntegerType class >> byte [
	"Answer the type of integers from 0 to 255 or from -128 to 127, as `u1` and `s1` are."

	^ self new beByte
]

{ #category : 'initialization' }
KSIntegerType >> beByte [

	isByte := true
]

{ #category : 'comparing' }
KSIntegerType >> canCompare: aType with: anOperator [

	^ aType isNumberType
]

{ #category : 'casts' }
KSIntegerType >> castSelector [

	^ #castToInteger:
]

{ #category : 'combining' }
KSIntegerType >> combinedWith: aType [

	^ aType isNumberType
		  ifTrue: [
				  aType isIntegerType
					  ifTrue: [ self class new ]
					  ifFalse: [ aType ] ]
		  ifFalse: [ super combinedWith: aType ]
]

{ #category : 'initialization' }
KSIntegerType >> initialize [

	super initialize.
	isByte := false
]

{ #category : 'testing' }
KSIntegerType >> isByte [

	^ isByte
]

{ #category : 'testing' }
KSIntegerType >> isIntegerType [

	^ true
]

{ #category : 'testing' }
KSIntegerType >> isNumberType [

	^ true
]

{ #category : 'accessing' }
KSIntegerType >> label [

	^ 'integer'
]

{ #category : 'members' }
KSIntegerType >> memberNamed: aName [

	aName = 'to_s' ifTrue: [ ^ KSMember operator: #textFromInteger: answering: KSStringType new ].
	^ nil
]
