"
I am a field of a type. My subclasses are the parameters, the fields that are read, and those that are computed.

	field := description type fieldNamed: 'width'.
	field path         ""'/seq/0'""
	field valueType    ""a KSIntegerType""
	field valueFor: aStruct

index is my place in the values of a structure. uses says for what the expressions of the description need me, so that a badly chosen name gives a warning.
"
Class {
	#name : 'KSField',
	#superclass : 'Object',
	#instVars : [
		'name',
		'path',
		'owner',
		'index',
		'doc',
		'docRef',
		'valueType',
		'uses'
	],
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'checking' }
KSField >> checkIn: aScope [
	"Check my expressions."

	
]

{ #category : 'accessing' }
KSField >> doc [

	^ doc
]

{ #category : 'initialization' }
KSField >> doc: aString ref: anotherString [

	doc := aString.
	docRef := anotherString
]

{ #category : 'accessing' }
KSField >> docRef [

	^ docRef
]

{ #category : 'accessing' }
KSField >> index [
	"Answer my place in the values of a structure."

	^ index
]

{ #category : 'initialization' }
KSField >> index: anInteger [

	index := anInteger
]

{ #category : 'initialization' }
KSField >> initialize [

	super initialize.
	uses := Set new
]

{ #category : 'testing' }
KSField >> isComputed [
	"Answer whether my value comes from an expression alone, and not from bytes of mine."

	^ false
]

{ #category : 'testing' }
KSField >> isField [

	^ true
]

{ #category : 'testing' }
KSField >> isInstance [
	"Answer whether I am only read or computed when I am asked for."

	^ false
]

{ #category : 'testing' }
KSField >> isLiteral [

	^ false
]

{ #category : 'checking' }
KSField >> linkIn: aScope [
	"Find the types and enumerations I name."

	
]

{ #category : 'accessing' }
KSField >> name [

	^ name
]

{ #category : 'accessing' }
KSField >> namePath [
	"Answer the place in the file where my name is written."

	^ path , '/id'
]

{ #category : 'checking' }
KSField >> noteUse: aName [
	"An expression needs me. aName is the name I should have if I am used for nothing else, or nil."

	uses add: aName
]

{ #category : 'accessing' }
KSField >> owner [
	"Answer the KSTypeSpec I am a field of."

	^ owner
]

{ #category : 'accessing' }
KSField >> path [
	"Answer my place in the file, such as '/seq/0' or '/instances/width'."

	^ path
]

{ #category : 'checking' }
KSField >> prepareWith: aProblemList [
	"An expression needs my type."

	
]

{ #category : 'printing' }
KSField >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << (name ifNil: [ '' ]) << ')'
]

{ #category : 'checking' }
KSField >> reportNameTo: aProblemList [
	"Warn when I only hold the size or the count of one field, and my name does not say so."

	| wanted |
	uses size = 1 ifFalse: [ ^ self ].
	wanted := uses anyOne.
	(wanted isNil or: [ wanted = name ]) ifTrue: [ ^ self ].
	aProblemList add: (KSProblem
			 warning: (String streamContents: [ :stream |
					  stream << 'the usual name for this field is ' << wanted printString << ', because it is used for nothing else' ])
			 at: self namePath
			 in: owner fileName)
]

{ #category : 'checking' }
KSField >> resolveArguments: expressions in: aScope [

	expressions ifEmpty: [ ^ expressions ].
	^ KSExpressionError signal: (String streamContents: [ :stream | stream << 'the field ' << name << ' takes no arguments' ])
]

{ #category : 'initialization' }
KSField >> setName: aName path: aPath owner: aTypeSpec [

	name := aName.
	path := aPath.
	owner := aTypeSpec
]

{ #category : 'accessing' }
KSField >> sizeInBits [
	"Answer the size I always have in the data, or nil."

	^ nil
]

{ #category : 'reading' }
KSField >> valueFor: aStruct [
	"Answer my value in a structure, which is read or computed now if it was not yet."

	^ aStruct ksValueOf: self
]

{ #category : 'accessing' }
KSField >> valueType [
	"Answer the KSType of my value."

	^ valueType
]
