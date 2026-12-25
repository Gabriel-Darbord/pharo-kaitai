"
I say what the names in an expression stand for: the fields of a type, the types and enumerations seen from it, and `_`.

	scope := KSScope spec: aTypeSpec problems: KSProblemList new.
	(KSExpressionParser parse: 'len + 1') resolveIn: scope    ""a KSIntegerType""

Types and enumerations are looked for in the type itself, then in the types around it, then among all files of the load.
"
Class {
	#name : 'KSScope',
	#superclass : 'Object',
	#instVars : [
		'spec',
		'itemType',
		'problems',
		'purpose'
	],
	#category : 'Kaitai-Core-Loading',
	#package : 'Kaitai-Core',
	#tag : 'Loading'
}

{ #category : 'instance creation' }
KSScope class >> spec: aTypeSpec problems: aProblemList [

	^ self new setSpec: aTypeSpec problems: aProblemList
]

{ #category : 'checking' }
KSScope >> check: anExpression [
	"Compute the type of an expression of the description, or answer nil after reporting what is wrong."

	^ self report: anExpression path during: [ anExpression resolveIn: self ]
]

{ #category : 'checking' }
KSScope >> check: anExpression expecting: aBlock named: aString [
	"Compute the type of an expression, and report it when aBlock answers false for the type."

	^ self report: anExpression path during: [
			  | type |
			  type := anExpression resolveIn: self.
			  (aBlock value: type) ifFalse: [
				  KSExpressionError signal:
					  (String streamContents: [ :stream | stream << 'expected ' << aString << ', found ' << type label ]) ].
			  type ]
]

{ #category : 'checking' }
KSScope >> checkBoolean: anExpression [

	^ self check: anExpression expecting: [ :type | type isBooleanType ] named: 'a boolean'
]

{ #category : 'checking' }
KSScope >> checkInteger: anExpression [

	^ self check: anExpression expecting: [ :type | type isIntegerType ] named: 'an integer'
]

{ #category : 'checking' }
KSScope >> checkInteger: anExpression naming: aString [
	"Check an expression that gives the size or the count of a field. A field used for nothing else should be named aString."

	purpose := anExpression isName
		           ifTrue: [ aString ]
		           ifFalse: [ nil ].
	^ [ self checkInteger: anExpression ] ensure: [ purpose := nil ]
]

{ #category : 'looking up' }
KSScope >> enumNamed: aTypeName [

	^ (spec findEnum: aTypeName) ifNil: [
			  KSExpressionError signal: (String streamContents: [ :stream |
					   stream << 'there is no enum ' << aTypeName printString printString << ' seen from ' << spec name ]) ]
]

{ #category : 'accessing' }
KSScope >> itemType [
	"Answer the type of `_`, or nil where there is none."

	^ itemType
]

{ #category : 'looking up' }
KSScope >> memberNamed: aName [
	"Answer the KSField or KSMember that a name stands for."

	^ ((KSStructType for: spec) memberNamed: aName) ifNil: [
			  KSExpressionError signal:
				  (String streamContents: [ :stream | stream << 'the type ' << spec name << ' has no field ' << aName printString ]) ]
]

{ #category : 'checking' }
KSScope >> noteUseOf: aMember [
	"An expression needs a field. An instance has to know its type first."

	aMember isField ifTrue: [
			aMember
				prepareWith: problems;
				noteUse: purpose ]
]

{ #category : 'accessing' }
KSScope >> problems [

	^ problems
]

{ #category : 'checking' }
KSScope >> report: aPath during: aBlock [

	^ problems at: aPath in: spec fileName do: aBlock
]

{ #category : 'initialization' }
KSScope >> setItemType: aType [

	itemType := aType
]

{ #category : 'initialization' }
KSScope >> setSpec: aTypeSpec problems: aProblemList [

	spec := aTypeSpec.
	problems := aProblemList
]

{ #category : 'looking up' }
KSScope >> sizeInBitsOf: aTypeName [
	"Answer the size of all values of a type, or nil when the data decides it."

	| size |
	aTypeName builtInType ifNil: [ ^ (self specNamed: aTypeName) sizeInBits ].
	size := aTypeName builtInSizeInBits.
	(size isNil or: [ aTypeName endianSuffix isNotNil ]) ifTrue: [
			^ KSExpressionError signal:
				  (String streamContents: [ :stream | stream << 'the type ' << aTypeName printString << ' has no size' ]) ].
	^ size
]

{ #category : 'looking up' }
KSScope >> sizeInBytesOfSpec [

	^ (spec sizeInBits ifNil: [
		   KSExpressionError signal:
			   (String streamContents: [ :stream | stream << 'the size of ' << spec name << ' depends on the data' ]) ]) + 7 // 8
]

{ #category : 'accessing' }
KSScope >> spec [

	^ spec
]

{ #category : 'looking up' }
KSScope >> specNamed: aTypeName [

	^ (spec findType: aTypeName) ifNil: [
			  KSExpressionError signal: (String streamContents: [ :stream |
					   stream << 'there is no type ' << aTypeName printString printString << ' seen from ' << spec name ]) ]
]

{ #category : 'looking up' }
KSScope >> typeNamed: aTypeName [
	"Answer the KSType with a name."

	aTypeName isArray ifTrue: [ ^ KSArrayType of: (self typeNamed: aTypeName asElement) ].
	^ aTypeName builtInType ifNil: [ KSStructType for: (self specNamed: aTypeName) ]
]

{ #category : 'accessing' }
KSScope >> withItemType: aType [

	^ self copy setItemType: aType
]
