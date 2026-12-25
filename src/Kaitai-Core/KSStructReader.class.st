"
I read a structure of another type. With a frame, it gets a stream of its own with only those bytes.

spec is nil for an opaque type: a subclass of KSStruct written in Pharo reads it.
"
Class {
	#name : 'KSStructReader',
	#superclass : 'KSReader',
	#instVars : [
		'typeName',
		'spec',
		'frame',
		'process',
		'parentExpression',
		'hasNoParent',
		'isExternal',
		'isFindingParent'
	],
	#category : 'Kaitai-Core-Readers',
	#package : 'Kaitai-Core',
	#tag : 'Readers'
}

{ #category : 'visiting' }
KSStructReader >> acceptGenerator: aGenerator [

	^ aGenerator visitStructReader: self
]

{ #category : 'checking' }
KSStructReader >> addParentSpecTo: aSet in: aScope [
	"Add the type of the parent I give to my structures, as far as it is known."

	| type |
	(hasNoParent or: [ isFindingParent ]) ifTrue: [ ^ self ].
	parentExpression ifNil: [ ^ aSet add: aScope spec ].
	isFindingParent := true.
	type := aScope check: parentExpression.
	isFindingParent := false.
	(type isNotNil and: [ type isStructType and: [ type spec isNotNil ] ]) ifTrue: [ aSet add: type spec ]
]

{ #category : 'initialization' }
KSStructReader >> beWithoutParent [

	hasNoParent := true
]

{ #category : 'checking' }
KSStructReader >> checkArgumentsIn: aScope [

	| parameters |
	parameters := spec parameters.
	parameters size = typeName arguments size ifFalse: [
			^ KSExpressionError signal: (String streamContents: [ :stream |
						   stream << 'the type ' << spec name << ' has ' << parameters size printString << ' parameters, found '
						   << typeName arguments size printString << ' arguments' ]) ].
	typeName arguments with: parameters do: [ :argument :parameter |
			| type |
			type := argument resolveIn: aScope.
			(parameter valueType accepts: type) ifFalse: [
					^ KSExpressionError signal: (String streamContents: [ :stream |
							   stream << 'the parameter ' << parameter name << ' is ' << parameter valueType label << ', found ' << type label ]) ] ]
]

{ #category : 'checking' }
KSStructReader >> checkIn: aScope naming: aString [

	frame ifNotNil: [ frame checkIn: aScope naming: aString ].
	process ifNotNil: [ process checkIn: aScope ].
	parentExpression ifNotNil: [
		aScope check: parentExpression expecting: [ :type | type isStructType ] named: 'a structure or `false`' ].
	aScope
		report: typeName path
		during: [ spec ifNil: [ typeName arguments do: [ :each | each resolveIn: aScope ] ] ifNotNil: [ self checkArgumentsIn: aScope ] ]
]

{ #category : 'accessing' }
KSStructReader >> frame [

	^ frame
]

{ #category : 'testing' }
KSStructReader >> hasNoParent [
	"Answer whether the description says `parent: false`."

	^ hasNoParent
]

{ #category : 'initialization' }
KSStructReader >> initialize [

	super initialize.
	hasNoParent := false.
	isExternal := false.
	isFindingParent := false
]

{ #category : 'testing' }
KSStructReader >> isExternal [
	"Answer whether my type is written in another file, or in Pharo. Such a structure has no parent, and does not know the root of the one that holds it."

	^ isExternal
]

{ #category : 'testing' }
KSStructReader >> isStructReader [

	^ true
]

{ #category : 'checking' }
KSStructReader >> linkIn: aScope [

	aScope report: typeName path during: [
			spec := aScope spec findType: typeName.
			(spec isNil and: [ aScope spec allowsOpaqueTypes not ]) ifTrue: [ aScope specNamed: typeName ] ].
	isExternal := spec isNil or: [ spec rootSpec ~~ aScope spec rootSpec ].
	isExternal ifFalse: [ spec addUser: self in: aScope ]
]

{ #category : 'reading' }
KSStructReader >> newStruct [

	^ spec ifNil: [ (KSStruct named: typeName printString) new ] ifNotNil: [ spec newStruct ]
]

{ #category : 'accessing' }
KSStructReader >> parentExpression [

	^ parentExpression
]

{ #category : 'initialization' }
KSStructReader >> parentExpression: anExpression [

	parentExpression := anExpression
]

{ #category : 'reading' }
KSStructReader >> parentIn: aStruct [

	hasNoParent ifTrue: [ ^ nil ].
	^ parentExpression ifNil: [ aStruct ] ifNotNil: [ parentExpression evaluateIn: aStruct ]
]

{ #category : 'accessing' }
KSStructReader >> process [

	^ process
]

{ #category : 'initialization' }
KSStructReader >> setTypeName: aTypeName frame: aFrame process: aProcessCall [

	typeName := aTypeName.
	frame := aFrame.
	process := aProcessCall
]

{ #category : 'accessing' }
KSStructReader >> sizeInBits [

	frame ifNotNil: [ ^ frame sizeInBits ].
	^ spec ifNotNil: [ spec sizeInBits ]
]

{ #category : 'accessing' }
KSStructReader >> spec [
	"Answer the KSTypeSpec of what I read, or nil when it is a type written in Pharo."

	^ spec
]

{ #category : 'testing' }
KSStructReader >> startsAtByte [

	^ frame isNotNil
]

{ #category : 'testing' }
KSStructReader >> startsTree [
	"Answer whether my structure is a root itself. A type from inside another file has none."

	^ isExternal and: [ spec isNil or: [ spec isTopLevel ] ]
]

{ #category : 'accessing' }
KSStructReader >> typeName [

	^ typeName
]

{ #category : 'reading' }
KSStructReader >> valueIn: aStruct from: aStream [

	| child stream |
	child := self newStruct.
	typeName arguments ifNotEmpty: [ :arguments | child ksArguments: (arguments collect: [ :each | each evaluateIn: aStruct ]) ].
	stream := frame ifNil: [ aStream ] ifNotNil: [
			          process
				          ifNil: [ frame streamIn: aStruct from: aStream ]
				          ifNotNil: [ aStream streamOnUnpacked: (process bytesFrom: (frame bytesIn: aStruct from: aStream) in: aStruct) ] ].
	isExternal ifTrue: [
			^ aStruct
				  ksFrom: stream
				  parent: nil
				  root: (self startsTree ifTrue: [ child ])
				  read: child ].
	^ aStruct
		  ksFrom: stream
		  parent: (self parentIn: aStruct)
		  root: aStruct ksRoot
		  read: child
]

{ #category : 'accessing' }
KSStructReader >> valueType [

	^ KSStructType for: spec
]
