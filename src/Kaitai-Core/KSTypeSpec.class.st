"
I am one type of a description: the top-level one of a file, or one below `types`. I hold what a KSInterpretedStruct needs to read itself, and what the generator needs to write a class.

	spec := (KSDescription fromFile: 'png.ksy') type.
	spec fieldNamed: 'magic'.
	spec types keys

- owner is the type around me, nil for a top-level type.
- fields has all my fields by name: parameters, then `seq`, then instances. The index of a field is its place there.
- users are the readers of all fields that hold a structure of mine. They tell which type `_parent` has.
"
Class {
	#name : 'KSTypeSpec',
	#superclass : 'Object',
	#instVars : [
		'name',
		'path',
		'fileName',
		'owner',
		'parameters',
		'seq',
		'instances',
		'types',
		'enums',
		'endian',
		'bitEndian',
		'encoding',
		'doc',
		'docRef',
		'titleExpression',
		'fields',
		'users',
		'library',
		'parentSpec',
		'sizeInBits',
		'allowsOpaqueTypes'
	],
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'initialization' }
KSTypeSpec >> addField: aField [

	fields at: aField name put: aField.
	aField index: fields size
]

{ #category : 'checking' }
KSTypeSpec >> addUser: aReader in: aScope [
	"A field of the type of aScope holds structures of my type."

	users add: aScope -> aReader
]

{ #category : 'accessing' }
KSTypeSpec >> allSpecs [
	"Answer all types of my file and of every file that was loaded with it."

	^ library values flatCollect: [ :each | each allTypes ]
]

{ #category : 'accessing' }
KSTypeSpec >> allTypes [
	"Answer me and all types written below me."

	^ Array streamContents: [ :out |
			  out nextPut: self.
			  types do: [ :each | out nextPutAll: each allTypes ] ]
]

{ #category : 'testing' }
KSTypeSpec >> allowsOpaqueTypes [
	"Answer whether a type without a description may be a class written in Pharo: `ks-opaque-types`."

	^ allowsOpaqueTypes ifNil: [ owner isNotNil and: [ owner allowsOpaqueTypes ] ]
]

{ #category : 'initialization' }
KSTypeSpec >> allowsOpaqueTypes: aBoolean [

	allowsOpaqueTypes := aBoolean
]

{ #category : 'accessing' }
KSTypeSpec >> bitEndian [

	^ bitEndian ifNil: [ owner ifNil: [ #be ] ifNotNil: [ owner bitEndian ] ]
]

{ #category : 'initialization' }
KSTypeSpec >> bitEndian: aSymbol [

	bitEndian := aSymbol
]

{ #category : 'checking' }
KSTypeSpec >> checkWith: aProblemList [
	"Check all my expressions."

	| scope |
	scope := KSScope spec: self problems: aProblemList.
	self endianSwitch ifNotNil: [ :switch | switch checkIn: scope ].
	titleExpression ifNotNil: [ scope check: titleExpression expecting: [ :type | type isStringType ] named: 'a text' ].
	fields do: [ :each | each checkIn: scope ]
]

{ #category : 'accessing' }
KSTypeSpec >> computeSizeInBits [
	"Fields of bits follow one another without a gap. Any other field starts at a whole byte."

	| sum |
	sum := 0.
	seq do: [ :each |
			| size |
			size := each sizeInBits ifNil: [ ^ nil ].
			each startsAtByte ifTrue: [ sum := sum roundUpTo: 8 ].
			sum := sum + size ].
	^ sum
]

{ #category : 'accessing' }
KSTypeSpec >> doc [

	^ doc
]

{ #category : 'initialization' }
KSTypeSpec >> doc: aString ref: anotherString [

	doc := aString.
	docRef := anotherString
]

{ #category : 'accessing' }
KSTypeSpec >> docRef [

	^ docRef
]

{ #category : 'accessing' }
KSTypeSpec >> encoding [

	^ encoding ifNil: [ owner ifNotNil: [ owner encoding ] ]
]

{ #category : 'initialization' }
KSTypeSpec >> encoding: aString [

	encoding := aString
]

{ #category : 'accessing' }
KSTypeSpec >> endian [
	"Answer #le, #be, a KSEndianSwitch, or nil when no file says it. A type takes that of the type around it."

	^ endian ifNil: [ owner ifNotNil: [ owner endian ] ]
]

{ #category : 'initialization' }
KSTypeSpec >> endian: anObject [

	endian := anObject
]

{ #category : 'accessing' }
KSTypeSpec >> endianSwitch [
	"Answer the KSEndianSwitch that I have myself, or nil."

	^ endian isSymbol
		  ifTrue: [ nil ]
		  ifFalse: [ endian ]
]

{ #category : 'accessing' }
KSTypeSpec >> enums [
	"Answer the KSEnumSpecs written below me, by name."

	^ enums
]

{ #category : 'accessing' }
KSTypeSpec >> fieldNamed: aName [

	^ fields at: aName ifAbsent: [ nil ]
]

{ #category : 'accessing' }
KSTypeSpec >> fieldNames [

	^ fields keys
]

{ #category : 'accessing' }
KSTypeSpec >> fields [
	"Answer all my fields: parameters, then those of `seq`, then instances."

	^ fields values
]

{ #category : 'accessing' }
KSTypeSpec >> fileName [

	^ fileName
]

{ #category : 'looking up' }
KSTypeSpec >> findEnum: aTypeName [
	"Answer the KSEnumSpec that a name means when I use it, or nil."

	| spec name0 |
	name0 := aTypeName names last.
	aTypeName names size > 1 ifTrue: [
			spec := self findTypeNamed: aTypeName names allButLast isAbsolute: aTypeName isAbsolute.
			^ spec ifNotNil: [ spec enums at: name0 ifAbsent: [ nil ] ] ].
	spec := aTypeName isAbsolute
		        ifTrue: [ self rootSpec ]
		        ifFalse: [ self ].
	[ spec isNil ] whileFalse: [
			spec enums at: name0 ifPresent: [ :found | ^ found ].
			spec := spec owner ].
	^ nil
]

{ #category : 'looking up' }
KSTypeSpec >> findType: aTypeName [
	"Answer the KSTypeSpec that a name means when I use it, or nil."

	^ self findTypeNamed: aTypeName names isAbsolute: aTypeName isAbsolute
]

{ #category : 'looking up' }
KSTypeSpec >> findTypeNamed: names isAbsolute: aBoolean [

	| spec first |
	spec := aBoolean
		        ifTrue: [ self rootSpec ]
		        ifFalse: [ self ].
	[ spec isNil ] whileFalse: [
			(spec typeBelow: names) ifNotNil: [ :found | ^ found ].
			spec := spec owner ].
	first := names first.
	^ (first = self rootSpec name
		   ifTrue: [ self rootSpec ]
		   ifFalse: [ library at: first ifAbsent: [ ^ nil ] ]) typeBelow: names allButFirst
]

{ #category : 'initialization' }
KSTypeSpec >> initialize [

	super initialize.
	parameters := #(  ).
	seq := #(  ).
	instances := #(  ).
	types := OrderedDictionary new.
	enums := OrderedDictionary new.
	fields := OrderedDictionary new.
	users := OrderedCollection new
]

{ #category : 'accessing' }
KSTypeSpec >> instances [

	^ instances
]

{ #category : 'testing' }
KSTypeSpec >> isTopLevel [

	^ self rootSpec == self
]

{ #category : 'checking' }
KSTypeSpec >> linkWith: aProblemList [
	"Find the types and enumerations that my fields name."

	| scope |
	scope := KSScope spec: self problems: aProblemList.
	fields do: [ :each | each linkIn: scope ]
]

{ #category : 'accessing' }
KSTypeSpec >> name [

	^ name
]

{ #category : 'accessing' }
KSTypeSpec >> names [
	"Answer my name after those of the types I am written in, the outermost first."

	^ owner ifNil: [ { name } ] ifNotNil: [ owner names copyWith: name ]
]

{ #category : 'reading' }
KSTypeSpec >> newStruct [

	^ KSInterpretedStruct new setType: self
]

{ #category : 'reading' }
KSTypeSpec >> numberOfFields [

	^ fields size
]

{ #category : 'accessing' }
KSTypeSpec >> owner [
	"Answer the type I am written in, or nil when I am the top-level type of a file."

	^ owner
]

{ #category : 'accessing' }
KSTypeSpec >> parameters [

	^ parameters
]

{ #category : 'accessing' }
KSTypeSpec >> parentSpec [
	"Answer the type `_parent` has in all my structures, or nil when they are used in several types or in none."

	| found |
	parentSpec ifNotNil: [ ^ parentSpec ifEmpty: [ nil ] ifNotEmpty: [ parentSpec first ] ].
	parentSpec := #(  ).
	found := IdentitySet new.
	users do: [ :each | each value addParentSpecTo: found in: each key ].
	found size = 1 ifTrue: [ parentSpec := found asArray ].
	^ found size = 1
		  ifTrue: [ found anyOne ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
KSTypeSpec >> path [
	"Answer my path in the file: '/' or one such as '/types/chunk'."

	^ path
]

{ #category : 'printing' }
KSTypeSpec >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << name << ')'
]

{ #category : 'accessing' }
KSTypeSpec >> rootSpec [
	"Answer the top-level type of my file."

	^ owner ifNil: [ self ] ifNotNil: [ owner rootSpec ]
]

{ #category : 'accessing' }
KSTypeSpec >> seq [

	^ seq
]

{ #category : 'initialization' }
KSTypeSpec >> setInstances: aCollection [

	instances := aCollection
]

{ #category : 'initialization' }
KSTypeSpec >> setName: aName path: aPath fileName: aFileName owner: aTypeSpec library: aDictionary [

	name := aName.
	path := aPath.
	fileName := aFileName.
	owner := aTypeSpec.
	library := aDictionary
]

{ #category : 'initialization' }
KSTypeSpec >> setParameters: aCollection [

	parameters := aCollection
]

{ #category : 'initialization' }
KSTypeSpec >> setSeq: aCollection [

	seq := aCollection
]

{ #category : 'accessing' }
KSTypeSpec >> sizeInBits [
	"Answer the size that all my structures have, or nil when the data decides it."

	sizeInBits ifNil: [
			sizeInBits := #dynamic.
			sizeInBits := self computeSizeInBits ifNil: [ #dynamic ] ].
	^ sizeInBits == #dynamic
		  ifTrue: [ nil ]
		  ifFalse: [ sizeInBits ]
]

{ #category : 'accessing' }
KSTypeSpec >> titleExpression [

	^ titleExpression
]

{ #category : 'initialization' }
KSTypeSpec >> titleExpression: anExpression [

	titleExpression := anExpression
]

{ #category : 'looking up' }
KSTypeSpec >> typeBelow: names [
	"Answer the type that a path of names leads to from me, or nil."

	^ names inject: self into: [ :spec :each | spec types at: each ifAbsent: [ ^ nil ] ]
]

{ #category : 'accessing' }
KSTypeSpec >> types [
	"Answer the types written below me, by name."

	^ types
]
