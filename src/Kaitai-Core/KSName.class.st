"
I am a name that stands alone: a field of the structure, or one of `_`, `_index`, `_io`, `_parent`, `_root` and `_sizeof`.

	KSExpressionParser parse: 'len_body'

`access` is found by #resolveIn: and answers my value for a structure: a KSField or a KSMember.
"
Class {
	#name : 'KSName',
	#superclass : 'KSExpression',
	#instVars : [
		'name',
		'access'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSName class >> name: aString [

	^ self new setName: aString
]

{ #category : 'visiting' }
KSName >> acceptGenerator: aGenerator [

	^ aGenerator visitName: self
]

{ #category : 'accessing' }
KSName >> access [
	"Answer the KSField or KSMember of the structure I stand for, or nil for `_`, `_index` and `_sizeof`."

	^ access
]

{ #category : 'resolving' }
KSName >> computeTypeIn: aScope [

	name = '_' ifTrue: [ ^ aScope itemType ifNil: [ KSExpressionError signal: '`_` has no value here' ] ].
	name = '_index' ifTrue: [ ^ KSIntegerType new ].
	name = '_sizeof' ifTrue: [
			access := KSLiteral value: aScope sizeInBytesOfSpec.
			^ KSIntegerType new ].
	access := aScope memberNamed: name.
	aScope noteUseOf: access.
	^ access valueType
]

{ #category : 'evaluating' }
KSName >> evaluateIn: aStruct [

	name = '_' ifTrue: [ ^ aStruct ksItem ].
	name = '_index' ifTrue: [ ^ aStruct ksIndex ].
	name = '_sizeof' ifTrue: [ ^ access value ].
	^ access valueFor: aStruct
]

{ #category : 'testing' }
KSName >> isName [

	^ true
]

{ #category : 'accessing' }
KSName >> name [

	^ name
]

{ #category : 'initialization' }
KSName >> setName: aString [

	name := aString
]

{ #category : 'accessing' }
KSName >> sizeInBits [

	^ access ifNotNil: [ access sizeInBits ]
]
