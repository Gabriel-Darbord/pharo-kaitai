"
I am a parameter of a type, below `params`. The type of the field that uses my owner gives me a value, as in `type: entry(5)`.
"
Class {
	#name : 'KSParameter',
	#superclass : 'KSField',
	#instVars : [
		'typeName',
		'enumName'
	],
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'checking' }
KSParameter >> linkIn: aScope [

	valueType := KSAnyType new.
	aScope report: typeName path during: [ valueType := aScope typeNamed: typeName ].
	enumName ifNotNil: [ aScope report: enumName path during: [ valueType := KSEnumType for: (aScope enumNamed: enumName) ] ]
]

{ #category : 'initialization' }
KSParameter >> setTypeName: aTypeName enumName: anotherTypeName [

	typeName := aTypeName.
	enumName := anotherTypeName
]
