"
I am a word of an expression. My kind is #number, #string, #interpolation, #name, #operator or #end.

	KSToken kind: #number value: 16 position: 1
"
Class {
	#name : 'KSToken',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'value',
		'position'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSToken class >> kind: aSymbol value: anObject position: anInteger [

	^ self new setKind: aSymbol value: anObject position: anInteger
]

{ #category : 'testing' }
KSToken >> is: aString [
	"Answer whether I am this operator, or this word."

	^ (kind = #operator or: [ kind = #name ]) and: [ value = aString ]
]

{ #category : 'accessing' }
KSToken >> kind [

	^ kind
]

{ #category : 'accessing' }
KSToken >> position [
	"Answer where I start in the text, counted from 1."

	^ position
]

{ #category : 'printing' }
KSToken >> printOn: aStream [

	kind = #end ifTrue: [ ^ aStream << 'the end' ].
	aStream << $`.
	value isString
		ifTrue: [ aStream << value ]
		ifFalse: [ aStream print: value ].
	aStream << $`
]

{ #category : 'initialization' }
KSToken >> setKind: aSymbol value: anObject position: anInteger [

	kind := aSymbol.
	value := anObject.
	position := anInteger
]

{ #category : 'accessing' }
KSToken >> value [

	^ value
]
