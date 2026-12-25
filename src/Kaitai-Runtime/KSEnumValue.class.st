"
I am one member of a KSEnum: a name and its integer.

	dog := (KSEnum named: 'animal' members: { 4 -> 'dog' }) at: 4.
	dog name.     ""'dog'""
	dog value     ""4""

Two members are equal when their enumerations have the same name and they have the same value, so the values of an interpreted description and of its generated classes compare equal.
"
Class {
	#name : 'KSEnumValue',
	#superclass : 'Object',
	#instVars : [
		'enumName',
		'name',
		'value'
	],
	#category : 'Kaitai-Runtime-Structures',
	#package : 'Kaitai-Runtime',
	#tag : 'Structures'
}

{ #category : 'instance creation' }
KSEnumValue class >> enum: anEnumName name: aName value: anInteger [

	^ self new setEnum: anEnumName name: aName value: anInteger
]

{ #category : 'comparing' }
KSEnumValue >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self species == anObject species and: [ value = anObject value and: [ enumName = anObject enumName ] ]
]

{ #category : 'accessing' }
KSEnumValue >> enumName [

	^ enumName
]

{ #category : 'comparing' }
KSEnumValue >> hash [

	^ value hash
]

{ #category : 'accessing' }
KSEnumValue >> name [

	^ name
]

{ #category : 'printing' }
KSEnumValue >> printOn: aStream [

	aStream << enumName << '::' << name
]

{ #category : 'initialization' }
KSEnumValue >> setEnum: anEnumName name: aName value: anInteger [

	enumName := anEnumName.
	name := aName.
	value := anInteger
]

{ #category : 'accessing' }
KSEnumValue >> value [

	^ value
]
