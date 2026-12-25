"
I am a structure read from bytes. My fields are asked for by the names they have in the description:

	png := description readFile: 'logo.png' asFileReference.
	(png at: 'ihdr') at: 'width'.
	png valueAt: 'ihdr.width'

An interpreted description answers KSInterpretedStruct. A generated class is a subclass of mine with one accessor for each field, and reads with #fromBytes: or #fromFile:.

All my own selectors and variables start with `ks`, because the names of the fields come from the descriptions.

ksField and ksIndex say which field, and which element of it, is being read. An error uses them to tell its path.

A type written by hand, for descriptions with `ks-opaque-types: true`, is a subclass of mine too. It says its name in the class method #ksyId, names its fields with their accessors in the class method #ksFields, and reads itself in #ksReadFields.
"
Class {
	#name : 'KSStruct',
	#superclass : 'Object',
	#instVars : [
		'ksStream',
		'ksParent',
		'ksRoot',
		'ksLittleEndian',
		'ksField',
		'ksIndex',
		'ksOwner',
		'ksOwnerField',
		'ksOwnerIndex'
	],
	#classInstVars : [
		'ksEnums',
		'ksSelectors'
	],
	#category : 'Kaitai-Runtime-Structures',
	#package : 'Kaitai-Runtime',
	#tag : 'Structures'
}

{ #category : 'reading' }
KSStruct class >> fromBytes: aByteArray [
	"Read a structure of my type from its bytes."

	^ self fromStream: (KSStream on: aByteArray)
]

{ #category : 'reading' }
KSStruct class >> fromFile: aFileReference [
	"Read a structure of my type from a file, given as a file reference or as a path."

	^ self fromStream: (KSStream onFile: aFileReference)
]

{ #category : 'reading' }
KSStruct class >> fromStream: aStream [
	"Read a structure of my type from a KSStream."

	^ self new ksReadFrom: aStream
]

{ #category : 'reading' }
KSStruct class >> fromStream: aStream arguments: anArray [
	"Read a structure of my type that has parameters."

	^ self new
		  ksArguments: anArray;
		  ksReadFrom: aStream
]

{ #category : 'description' }
KSStruct class >> isOpaqueType [
	"Answer whether descriptions may use me for a type they do not describe. Generated classes answer false."

	^ self ksyId isNotNil
]

{ #category : 'description' }
KSStruct class >> ksEnum: aName members: anArray [
	"Answer an enumeration of mine. anArray has the values, each followed by the name of its member. It is only used the first time."

	ksEnums ifNil: [ ksEnums := Dictionary new ].
	^ ksEnums at: aName ifAbsentPut: [
		  KSEnum
			  named: aName
			  members: (Array streamContents: [ :out | anArray pairsDo: [ :value :member | out nextPut: value -> member ] ]) ]
]

{ #category : 'description' }
KSStruct class >> ksFields [
	"Answer the names of my fields in the description, each followed by the selector of its accessor."

	^ #(  )
]

{ #category : 'description' }
KSStruct class >> ksForgetFields [
	"My methods were generated again."

	ksSelectors := nil.
	ksEnums := nil
]

{ #category : 'accessing' }
KSStruct class >> ksInstanceNames [
	"Answer the names of my computed fields in the description."

	^ #(  )
]

{ #category : 'description' }
KSStruct class >> ksSelectors [
	"Answer the accessors by the name of their field, in the order of the description."

	^ ksSelectors ifNil: [
			  ksSelectors := OrderedDictionary new.
			  self ksFields pairsDo: [ :field :selector | ksSelectors at: field put: selector ].
			  ksSelectors ]
]

{ #category : 'description' }
KSStruct class >> ksyId [
	"Answer the name my type has in descriptions, or nil when a description cannot use me."

	^ nil
]

{ #category : 'description' }
KSStruct class >> named: aName [
	"Answer the class written in Pharo for an opaque type. Only a class that says this name itself can be reached from a description."

	^ self allSubclasses
		  detect: [ :each | each isOpaqueType and: [ each ksyId = aName ] ]
		  ifNone: [ KSEvaluationError signal: 'no subclass of KSStruct reads the opaque type ' , aName ]
]

{ #category : 'fields' }
KSStruct >> at: aName [
	"Answer the value of the field that has this name in the description. A computed field is read now if it was not yet."

	^ self at: aName ifAbsent: [ KeyNotFound signalFor: aName in: self ]
]

{ #category : 'fields' }
KSStruct >> at: aName ifAbsent: aBlock [

	^ self perform: (self class ksSelectors at: aName ifAbsent: [ ^ aBlock value ])
]

{ #category : 'fields' }
KSStruct >> includesField: aName [

	^ self class ksSelectors includesKey: aName
]

{ #category : 'reading' }
KSStruct >> ksArguments: anArray [
	"Take the values of my parameters, in the order of the description. A type without parameters ignores them."

	
]

{ #category : 'private' }
KSStruct >> ksFailed: anError [

	| readError |
	readError := KSReadError from: anError.
	readError ifNil: [ ^ anError pass ].
	readError placeInStruct: ksStream session current.
	^ readError == anError
		  ifTrue: [ anError pass ]
		  ifFalse: [ readError signal ]
]

{ #category : 'fields' }
KSStruct >> ksFieldNames [
	"Answer the names of all my fields, computed ones included, in the order of the description."

	^ self class ksSelectors keys
]

{ #category : 'reading' }
KSStruct >> ksFrom: aStream parent: aParent root: aRoot read: aStruct [
	"Read a structure that belongs to the field I am reading. The structure is the last argument, so that a generated class can keep it in its variable once its stream is known to be good."

	aStruct
		ksOwner: self field: ksField index: ksIndex;
		ksLittleEndian: ksLittleEndian;
		ksStream: aStream parent: aParent root: aRoot;
		ksRead.
	^ aStruct
]

{ #category : 'reading' }
KSStruct >> ksGuard: aBlock [
	"Evaluate a read. An error leaves it as a KSReadError that knows its path and offset, and the session as it was before."

	| session outer depth value |
	session := ksStream session.
	outer := session current.
	depth := session depth.
	value := [
		         [
			         session enter: self.
			         aBlock value ]
			         on: Error
			         do: [ :error | self ksFailed: error ] ] ifCurtailed: [ session leaveTo: outer depth: depth ].
	session leaveTo: outer depth: depth.
	^ value
]

{ #category : 'testing' }
KSStruct >> ksHasRead: aName [
	"Answer whether the value of a field is there already. That of an instance may still have to be read."

	^ true
]

{ #category : 'reading' }
KSStruct >> ksIndex [
	"Answer `_index`: which element of a repeated field is being read, from 0."

	^ ksIndex
]

{ #category : 'reading' }
KSStruct >> ksInstance: aName do: aBlock [
	"Answer the value of a computed field. This happens at any time, also while another field of mine is being read."

	| field index value |
	field := ksField.
	index := ksIndex.
	ksField := aName.
	ksIndex := nil.
	value := [ self ksGuard: aBlock ] ifCurtailed: [
			         ksField := field.
			         ksIndex := index ].
	ksField := field.
	ksIndex := index.
	^ value
]

{ #category : 'reading' }
KSStruct >> ksInstance: aName on: aStream at: aPosition do: aBlock [
	"Answer the value of a computed field read from a stream. With a place, the stream is put back afterwards. Without one, aPosition is nil: the field is read where the stream is and moves it, as a field of the sequence does."

	| saved value |
	saved := aStream position.
	aPosition ifNotNil: [ aStream position: aPosition ].
	value := [
		         aBlock
			         on: KSReadError
			         do: [ :error |
					         error
						         placeInStream: aStream;
						         pass ] ] ifCurtailed: [ aStream position: saved ].
	aPosition ifNotNil: [ aStream position: saved ].
	^ value
]

{ #category : 'fields' }
KSStruct >> ksInstanceNames [
	"Answer the names of my computed fields, in the order of the description."

	^ self class ksInstanceNames
]

{ #category : 'reading' }
KSStruct >> ksIsLittleEndian [
	"Answer the byte order chosen from the data. It is an error to need one when no case matched."

	^ ksLittleEndian ifNil: [ KSUndecidedEndiannessError new signal ]
]

{ #category : 'reading' }
KSStruct >> ksKeep: aStruct [
	"Store an incomplete structure in the field that holds it. A computed field is not kept: it can be read again."

	| selector |
	(self class ksInstanceNames includes: aStruct ksOwnerField) ifTrue: [ ^ self ].
	selector := self class ksSelectors at: aStruct ksOwnerField ifAbsent: [ ^ self ].
	aStruct ksOwnerIndex ifNil: [ ^ self instVarNamed: selector put: aStruct ].
	(self perform: selector) size = aStruct ksOwnerIndex ifTrue: [ (self perform: selector) add: aStruct ]
]

{ #category : 'reading' }
KSStruct >> ksKeepPart [
	"A read stops while I am incomplete. Put me in my owner nevertheless, so that what was read can be looked at."

	ksOwner ifNil: [ ^ self ].
	ksOwner ksKeep: self.
	ksOwner ksKeepPart
]

{ #category : 'reading' }
KSStruct >> ksLittleEndian: aBoolean [
	"Take the byte order that my container has chosen from the data. A type that says its own byte order ignores it."

	ksLittleEndian := aBoolean
]

{ #category : 'structure' }
KSStruct >> ksOwner [
	"Answer the structure that read me. A description can give me another parent, or none, but never another owner."

	^ ksOwner
]

{ #category : 'reading' }
KSStruct >> ksOwner: aStruct field: aName index: anIndex [

	ksOwner := aStruct.
	ksOwnerField := aName.
	ksOwnerIndex := anIndex
]

{ #category : 'structure' }
KSStruct >> ksOwnerField [
	"Answer the name of the field of my owner that holds me."

	^ ksOwnerField
]

{ #category : 'structure' }
KSStruct >> ksOwnerIndex [
	"Answer my index, from 0, in the repeated field of my owner that holds me, or nil when the field is not repeated."

	^ ksOwnerIndex
]

{ #category : 'structure' }
KSStruct >> ksParent [
	"Answer the structure that contains me, `_parent` in a description. It is nil for the top-level structure."

	^ ksParent
]

{ #category : 'structure' }
KSStruct >> ksPath [
	"Answer the path from the top-level structure to me, or to the field I am reading, such as 'chunks[2].body.width'."

	| segments struct |
	segments := OrderedCollection new.
	ksField ifNotNil: [ segments addFirst: (self ksSegment: ksField at: ksIndex) ].
	struct := self.
	[ struct ksOwner isNil ] whileFalse: [
			segments addFirst: (self ksSegment: struct ksOwnerField at: struct ksOwnerIndex).
			struct := struct ksOwner ].
	^ '.' join: segments
]

{ #category : 'reading' }
KSStruct >> ksRead [

	| session outer depth |
	session := ksStream session.
	outer := session current.
	depth := session depth.
	session enter: self.
	self ksReadFields.
	ksField := nil.
	ksIndex := nil.
	session leaveTo: outer depth: depth
]

{ #category : 'reading' }
KSStruct >> ksReadFields [
	"Read the fields that are not computed, in the order they have in the data. Set ksField to the name of each before reading it, so that an error can tell its path."

	^ self subclassResponsibility
]

{ #category : 'reading' }
KSStruct >> ksReadFrom: aStream [
	"Read me as a top-level structure."

	self ksStream: aStream parent: nil root: self.
	self ksGuard: [ self ksRead ]
]

{ #category : 'places' }
KSStruct >> ksRecordsPositions [
	"Answer whether I know the place of my fields."

	^ false
]

{ #category : 'structure' }
KSStruct >> ksRoot [
	"Answer the top-level structure: `_root` in a description. It is nil in a type that another file takes from inside a description, since the top-level type is not there."

	^ ksRoot
]

{ #category : 'private' }
KSStruct >> ksSegment: aName at: anIndex [

	anIndex ifNil: [ ^ aName ].
	^ String streamContents: [ :out |
			  out << aName << $[.
			  out print: anIndex.
			  out << $] ]
]

{ #category : 'accessing' }
KSStruct >> ksSpanOf: aName [
	"Answer the place of a field in the data, or nil when it is not known. Only the interpreter keeps the places."

	^ nil
]

{ #category : 'structure' }
KSStruct >> ksStream [
	"Answer the stream I was read from: `_io` in a description."

	^ ksStream
]

{ #category : 'reading' }
KSStruct >> ksStream: aStream parent: aParent root: aRoot [

	ksStream := aStream.
	ksParent := aParent.
	ksRoot := aRoot
]

{ #category : 'printing' }
KSStruct >> ksTitle [
	"Answer the text that the description gives me with `to-string`, or nil."

	^ nil
]

{ #category : 'printing' }
KSStruct >> ksTitleFrom: aBlock [
	"Answer the text of aBlock, or nil when the fields it needs were not read."

	^ aBlock
		  on: Error
		  do: [ :error | (KSReadError from: error) ifNil: [ error pass ] ifNotNil: [ nil ] ]
]

{ #category : 'structure' }
KSStruct >> ksTypeName [
	"Answer the name of my type in the description."

	^ self class ksyId ifNil: [ self class name asString ]
]

{ #category : 'reading' }
KSStruct >> ksValueOf: aField [
	"Answer my value of a KSField of another type. A cast can lead here: what counts is the name."

	^ self at: aField name ifAbsent: [
			  KSEvaluationError signal:
				  (String streamContents: [ :stream | stream << 'the type ' << self ksTypeName << ' has no field ' << aField name ]) ]
]

{ #category : 'printing' }
KSStruct >> printOn: aStream [

	aStream << (self ksTitle ifNil: [ self ksTypeName ])
]

{ #category : 'fields' }
KSStruct >> valueAt: aPath [
	"Answer the value at the end of a path such as 'chunks[2].body.width'. The indexes count from 0, as in a description."

	| value |
	value := self.
	(aPath splitOn: $.) do: [ :segment |
			| parts |
			parts := segment splitOn: $[.
			value := value at: parts first.
			parts allButFirstDo: [ :index | value := value at: (index copyWithout: $]) asInteger + 1 ] ].
	^ value
]
