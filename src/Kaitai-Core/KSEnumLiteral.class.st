"
I am a member of an enumeration, written with the path of the enumeration.

	KSExpressionParser parse: 'animal::cat'
	KSExpressionParser parse: 'zoo::animal::cat'    ""animal belongs to the type zoo""
"
Class {
	#name : 'KSEnumLiteral',
	#superclass : 'KSExpression',
	#instVars : [
		'names',
		'value',
		'isAbsolute'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSEnumLiteral class >> names: anArray isAbsolute: aBoolean [

	^ self new setNames: anArray isAbsolute: aBoolean
]

{ #category : 'visiting' }
KSEnumLiteral >> acceptGenerator: aGenerator [

	^ aGenerator visitEnumLiteral: self
]

{ #category : 'resolving' }
KSEnumLiteral >> computeTypeIn: aScope [

	| enumSpec |
	enumSpec := aScope enumNamed: (KSTypeName
			             names: names allButLast
			             isAbsolute: isAbsolute
			             isArray: false
			             arguments: #(  )).
	(enumSpec enum includesName: names last) ifFalse: [
			^ KSExpressionError signal:
				  (String streamContents: [ :stream | stream << 'the enum ' << enumSpec name << ' has no member ' << names last printString ]) ].
	value := enumSpec enum named: names last.
	^ KSEnumType for: enumSpec
]

{ #category : 'evaluating' }
KSEnumLiteral >> evaluateIn: aStruct [

	^ value
]

{ #category : 'testing' }
KSEnumLiteral >> isConstant [

	^ true
]

{ #category : 'accessing' }
KSEnumLiteral >> memberName [

	^ names last
]

{ #category : 'initialization' }
KSEnumLiteral >> setNames: anArray isAbsolute: aBoolean [

	names := anArray.
	isAbsolute := aBoolean
]

{ #category : 'accessing' }
KSEnumLiteral >> value [
	"Answer the KSEnumValue I stand for."

	^ value
]
