"
I am the type of structures. My spec is their KSTypeSpec, or nil when the description does not tell which type it is, as for a parent that can have several types. Then only a cast gives access to the fields.

	KSStructType for: aTypeSpec
	KSStructType new
"
Class {
	#name : 'KSStructType',
	#superclass : 'KSType',
	#instVars : [
		'spec'
	],
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
KSStructType class >> for: aTypeSpec [

	^ self new setSpec: aTypeSpec
]

{ #category : 'comparing' }
KSStructType >> accepts: aType [

	^ aType isStructType and: [ spec isNil or: [ aType spec isNil or: [ spec == aType spec ] ] ]
]

{ #category : 'casts' }
KSStructType >> castSelector [

	^ #castToStruct:
]

{ #category : 'combining' }
KSStructType >> combinedWithSame: aType [

	^ spec == aType spec
		  ifTrue: [ self ]
		  ifFalse: [ self class new ]
]

{ #category : 'testing' }
KSStructType >> isStructType [

	^ true
]

{ #category : 'accessing' }
KSStructType >> label [

	^ spec ifNil: [ 'structure of an unknown type' ] ifNotNil: [ 'structure ' , spec name ]
]

{ #category : 'members' }
KSStructType >> memberNamed: aName [

	aName = '_io' ifTrue: [ ^ KSMember send: #ksStream answering: KSStreamType new ].
	aName = '_parent' ifTrue: [ ^ KSMember send: #ksParent answering: (self class for: (spec ifNotNil: [ spec parentSpec ])) ].
	aName = '_root' ifTrue: [ ^ KSMember send: #ksRoot answering: (self class for: (spec ifNotNil: [ spec rootSpec ])) ].
	^ spec ifNotNil: [ spec fieldNamed: aName ]
]

{ #category : 'initialization' }
KSStructType >> setSpec: aTypeSpec [

	spec := aTypeSpec
]

{ #category : 'accessing' }
KSStructType >> spec [
	"Answer the KSTypeSpec of my structures, or nil when it is not known which type they have."

	^ spec
]
