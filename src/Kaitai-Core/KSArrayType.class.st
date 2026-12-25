"
I am the type of repeated fields and of lists that are no byte arrays.

	KSArrayType of: KSIntegerType new
"
Class {
	#name : 'KSArrayType',
	#superclass : 'KSType',
	#instVars : [
		'elementType'
	],
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
KSArrayType class >> of: aType [

	^ self new setElementType: aType
]

{ #category : 'comparing' }
KSArrayType >> accepts: aType [

	^ (super accepts: aType) and: [ elementType accepts: aType elementType ]
]

{ #category : 'casts' }
KSArrayType >> castSelector [

	^ #castToArray:
]

{ #category : 'combining' }
KSArrayType >> combinedWithSame: aType [

	^ self class of: (elementType combinedWith: aType elementType)
]

{ #category : 'accessing' }
KSArrayType >> elementType [

	^ elementType
]

{ #category : 'accessing' }
KSArrayType >> label [

	^ 'array of ' , elementType label
]

{ #category : 'members' }
KSArrayType >> memberNamed: aName [

	^ KSMember forElementsNamed: aName type: elementType
]

{ #category : 'initialization' }
KSArrayType >> setElementType: aType [

	elementType := aType
]
