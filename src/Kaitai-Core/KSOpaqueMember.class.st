"
I am a field of a structure that no description knows, because its type is written in Pharo. An expression has to say which type it expects, as `header.size.as<u4>` does. The field is found by its name when the expression is evaluated.
"
Class {
	#name : 'KSOpaqueMember',
	#superclass : 'KSMember',
	#instVars : [
		'name'
	],
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
KSOpaqueMember class >> name: aString type: aType [

	^ self new setName: aString type: aType
]

{ #category : 'testing' }
KSOpaqueMember >> isNamed [

	^ true
]

{ #category : 'accessing' }
KSOpaqueMember >> name [

	^ name
]

{ #category : 'initialization' }
KSOpaqueMember >> setName: aString type: aType [

	self
		setSelector: #at:
		isOperator: false
		arguments: #(  )
		defaults: #(  )
		answering: aType.
	name := aString
]

{ #category : 'evaluating' }
KSOpaqueMember >> valueFor: aStruct [

	^ KSOperators valueOf: name in: aStruct
]
