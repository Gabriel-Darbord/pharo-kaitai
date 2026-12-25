"
I am an enumeration below `enums` of a description, in the type that owns me. #enum answers the KSEnum with the members.
"
Class {
	#name : 'KSEnumSpec',
	#superclass : 'Object',
	#instVars : [
		'name',
		'path',
		'owner',
		'enum',
		'docs'
	],
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'accessing' }
KSEnumSpec >> docOf: aMemberName [
	"Answer the `doc` of a member, or nil."

	^ docs at: aMemberName ifAbsent: [ nil ]
]

{ #category : 'accessing' }
KSEnumSpec >> enum [

	^ enum
]

{ #category : 'accessing' }
KSEnumSpec >> name [

	^ name
]

{ #category : 'accessing' }
KSEnumSpec >> owner [
	"Answer the KSTypeSpec I am written in."

	^ owner
]

{ #category : 'accessing' }
KSEnumSpec >> path [

	^ path
]

{ #category : 'initialization' }
KSEnumSpec >> setMembers: associations docs: aDictionary [

	enum := KSEnum named: name members: associations.
	docs := aDictionary
]

{ #category : 'initialization' }
KSEnumSpec >> setName: aName path: aPath owner: aTypeSpec [

	name := aName.
	path := aPath.
	owner := aTypeSpec
]
