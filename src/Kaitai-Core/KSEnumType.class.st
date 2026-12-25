"
I am the type of the values of one enumeration.

	KSEnumType for: anEnumSpec
"
Class {
	#name : 'KSEnumType',
	#superclass : 'KSType',
	#instVars : [
		'enumSpec'
	],
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
KSEnumType class >> for: anEnumSpec [

	^ self new setEnumSpec: anEnumSpec
]

{ #category : 'comparing' }
KSEnumType >> accepts: aType [

	^ self isSameEnumAs: aType
]

{ #category : 'comparing' }
KSEnumType >> canCompare: aType with: anOperator [

	^ (self isSameEnumAs: aType) and: [ #( '==' '!=' ) includes: anOperator ]
]

{ #category : 'combining' }
KSEnumType >> combinedWithSame: aType [

	^ (self isSameEnumAs: aType)
		  ifTrue: [ self ]
		  ifFalse: [ KSAnyType new ]
]

{ #category : 'accessing' }
KSEnumType >> enumSpec [

	^ enumSpec
]

{ #category : 'testing' }
KSEnumType >> isEnumType [

	^ true
]

{ #category : 'testing' }
KSEnumType >> isSameEnumAs: aType [

	^ aType isEnumType and: [ enumSpec == aType enumSpec ]
]

{ #category : 'accessing' }
KSEnumType >> label [

	^ 'enum ' , enumSpec name
]

{ #category : 'members' }
KSEnumType >> memberNamed: aName [

	aName = 'to_i' ifTrue: [ ^ KSMember operator: #integerFromEnum: answering: KSIntegerType new ].
	^ nil
]

{ #category : 'initialization' }
KSEnumType >> setEnumSpec: anEnumSpec [

	enumSpec := anEnumSpec
]
