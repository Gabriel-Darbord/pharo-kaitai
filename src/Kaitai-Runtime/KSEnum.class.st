"
I am an enumeration of a description: names for integers.

	animal := KSEnum named: 'animal' members: { 4 -> 'dog'. 7 -> 'cat' }.
	animal at: 4.         ""animal::dog""
	animal at: 5.         ""5, because no member has that value""
	animal named: 'cat'   ""animal::cat""
"
Class {
	#name : 'KSEnum',
	#superclass : 'Object',
	#instVars : [
		'name',
		'members',
		'membersByName'
	],
	#category : 'Kaitai-Runtime-Structures',
	#package : 'Kaitai-Runtime',
	#tag : 'Structures'
}

{ #category : 'instance creation' }
KSEnum class >> named: aName members: associations [
	"Answer an enumeration. Every association goes from an integer to the name of its member."

	^ self new setName: aName members: associations
]

{ #category : 'accessing' }
KSEnum >> at: anInteger [
	"Answer the member with this value, or the integer itself when there is none: data may hold values that the description does not name."

	^ members at: anInteger ifAbsent: [ anInteger ]
]

{ #category : 'testing' }
KSEnum >> includesName: aString [

	^ membersByName includesKey: aString
]

{ #category : 'accessing' }
KSEnum >> members [

	^ members values
]

{ #category : 'accessing' }
KSEnum >> name [

	^ name
]

{ #category : 'accessing' }
KSEnum >> named: aString [

	^ membersByName at: aString
]

{ #category : 'printing' }
KSEnum >> printOn: aStream [

	aStream << 'enum ' << name
]

{ #category : 'initialization' }
KSEnum >> setName: aName members: associations [

	name := aName.
	members := OrderedDictionary new.
	membersByName := Dictionary new.
	associations do: [ :each |
			| member |
			member := KSEnumValue enum: aName name: each value value: each key.
			members at: each key put: member.
			membersByName at: each value put: member ]
]
