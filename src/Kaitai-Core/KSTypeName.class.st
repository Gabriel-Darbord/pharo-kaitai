"
I am the name of a type as a description writes it: with the types it is nested in, with arguments when it has parameters, or with brackets when it stands for an array.

	KSExpressionParser parseTypeName: 'zip::entry(5)'
	KSExpressionParser parseTypeName: 'u4[]'
"
Class {
	#name : 'KSTypeName',
	#superclass : 'Object',
	#instVars : [
		'names',
		'isArray',
		'isAbsolute',
		'arguments',
		'path'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSTypeName class >> names: anArray isAbsolute: aBoolean isArray: anotherBoolean arguments: expressions [

	^ self new
		  setNames: anArray
		  isAbsolute: aBoolean
		  isArray: anotherBoolean
		  arguments: expressions
]

{ #category : 'accessing' }
KSTypeName >> arguments [

	^ arguments
]

{ #category : 'copying' }
KSTypeName >> asElement [
	"Answer the name of the type of my elements."

	^ self class
		  names: names
		  isAbsolute: isAbsolute
		  isArray: false
		  arguments: arguments
]

{ #category : 'built-in types' }
KSTypeName >> bitWidth [
	"Answer 12 for `b12`, or nil when I name no field of bits. The suffix `le` or `be` is no part of the width."

	| name digits |
	name := self simpleName ifNil: [ ^ nil ].
	name first = $b ifFalse: [ ^ nil ].
	digits := (self endianSuffix ifNil: [ name ] ifNotNil: [ name allButLast: 2 ]) allButFirst.
	(digits isNotEmpty and: [ digits allSatisfy: [ :each | each isDigit ] ]) ifFalse: [ ^ nil ].
	^ digits asInteger
]

{ #category : 'built-in types' }
KSTypeName >> builtInSizeInBits [
	"Answer the size of a number I name, or nil."

	self bitWidth ifNotNil: [ :width | ^ width ].
	^ self byteSize ifNotNil: [ :size | size * 8 ]
]

{ #category : 'built-in types' }
KSTypeName >> builtInType [
	"Answer the KSType I stand for when I name a type of the language, or nil."

	| name |
	name := self simpleName ifNil: [ ^ nil ].
	(#( 'str' 'strz' ) includes: name) ifTrue: [ ^ KSStringType new ].
	name = 'bytes' ifTrue: [ ^ KSBytesType new ].
	name = 'bool' ifTrue: [ ^ KSBooleanType new ].
	name = 'io' ifTrue: [ ^ KSStreamType new ].
	name = 'struct' ifTrue: [ ^ KSStructType for: nil ].
	name = 'any' ifTrue: [ ^ KSAnyType new ].
	self bitWidth ifNotNil: [ :width |
			^ width = 1
				  ifTrue: [ KSBooleanType new ]
				  ifFalse: [ KSIntegerType new ] ].
	self byteSize ifNil: [ ^ nil ].
	name first = $f ifTrue: [ ^ KSFloatType new ].
	^ self byteSize = 1
		  ifTrue: [ KSIntegerType byte ]
		  ifFalse: [ KSIntegerType new ]
]

{ #category : 'built-in types' }
KSTypeName >> byteSize [
	"Answer 4 for `u4`, `s4le` or `f4be`, or nil when I name no number of a fixed size."

	| name size |
	name := self simpleName ifNil: [ ^ nil ].
	(name size between: 2 and: 4) ifFalse: [ ^ nil ].
	size := (name at: 2) digitValue.
	(name first = $f
		 ifTrue: [ #( 4 8 ) ]
		 ifFalse: [
				 ('us' includes: name first)
					 ifTrue: [ #( 1 2 4 8 ) ]
					 ifFalse: [ #(  ) ] ]) detect: [ :each | each = size ] ifNone: [ ^ nil ].
	name size = 2 ifTrue: [ ^ size ].
	^ (size > 1 and: [ self endianSuffix isNotNil and: [ name size = 4 ] ])
		  ifTrue: [ size ]
		  ifFalse: [ nil ]
]

{ #category : 'built-in types' }
KSTypeName >> endianSuffix [
	"Answer #le or #be when my name ends with it, or nil."

	| name |
	name := self simpleName ifNil: [ ^ nil ].
	(name endsWith: 'le') ifTrue: [ ^ #le ].
	(name endsWith: 'be') ifTrue: [ ^ #be ].
	^ nil
]

{ #category : 'testing' }
KSTypeName >> isAbsolute [
	"Answer whether I start with `::`, which means: from the top-level type."

	^ isAbsolute
]

{ #category : 'testing' }
KSTypeName >> isArray [

	^ isArray
]

{ #category : 'built-in types' }
KSTypeName >> isText [
	"Answer whether I am `str` or `strz`."

	^ #( 'str' 'strz' ) includes: self simpleName
]

{ #category : 'accessing' }
KSTypeName >> names [

	^ names
]

{ #category : 'accessing' }
KSTypeName >> path [
	"Answer the place in the file where I am written."

	^ path
]

{ #category : 'accessing' }
KSTypeName >> path: aString [

	path := aString
]

{ #category : 'printing' }
KSTypeName >> printOn: aStream [

	isAbsolute ifTrue: [ aStream << '::' ].
	aStream << ('::' join: names).
	isArray ifTrue: [ aStream << '[]' ]
]

{ #category : 'initialization' }
KSTypeName >> setNames: anArray isAbsolute: aBoolean isArray: anotherBoolean arguments: expressions [

	names := anArray.
	isAbsolute := aBoolean.
	isArray := anotherBoolean.
	arguments := expressions
]

{ #category : 'accessing' }
KSTypeName >> simpleName [
	"Answer my only name, or nil when I have several. Only a simple name can be that of a built-in type."

	^ (names size = 1 and: [ isAbsolute not ])
		  ifTrue: [ names first ]
		  ifFalse: [ nil ]
]

{ #category : 'copying' }
KSTypeName >> withArguments: expressions [

	^ self class
		  names: names
		  isAbsolute: isAbsolute
		  isArray: isArray
		  arguments: expressions
]
