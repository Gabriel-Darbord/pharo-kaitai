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
		'ksOwnerIndex',
		'ksAssigned',
		'ksDisabled',
		'ksOriginalEnd',
		'ksFresh',
		'ksOriginalStart',
		'ksPrevious',
		'ksUnterminated',
		'ksStartLow'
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

{ #category : 'writing' }
KSStruct class >> ksBuild: values [

	^ self ksBuild: values arguments: #(  )
]

{ #category : 'writing' }
KSStruct class >> ksBuild: values arguments: arguments [

	^ self new ksBuild: values arguments: arguments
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

{ #category : 'writing' }
KSStruct class >> newStruct [

	^ self new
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

{ #category : 'writing' }
KSStruct >> at: name put: value [

	self ksCheckOwner.
	self ksAssign: value field: (self ksFieldNamed: name) depth: 1.
	self ksChanged.
	^ value
]

{ #category : 'fields' }
KSStruct >> includesField: aName [

	^ self class ksSelectors includesKey: aName
]

{ #category : 'reading' }
KSStruct >> ksArguments: anArray [
	"Take the values of my parameters, in the order of the description. A type without parameters ignores them."

	
]

{ #category : 'writing' }
KSStruct >> ksArgumentsFor: reader [

	^ (reader at: #arguments) collect: [ :argument | self ksEvaluate: argument item: nil ]
]

{ #category : 'writing' }
KSStruct >> ksAssign: value field: field depth: depth [

	| name newValue |
	name := field at: #name.
	self ksDuring: field index: nil do: [
			(#( parameter computed ) includes: (field at: #kind)) ifTrue: [ self ksReject: 'read only' at: field ].
			newValue := value ifNotNil: [
					            (field includesKey: #repeat)
						            ifTrue: [ self ksElements: value field: field depth: depth ]
						            ifFalse: [
								            self
									            ksElement: value
									            field: field
									            depth: depth
									            source: (value isDictionary ifTrue: [ self ksPositionedSource: field ]) ] ].
			self ksSet: name to: newValue.
			(field at: #kind) = #instance ifTrue: [
					(ksAssigned ifNil: [ ksAssigned := Set new ]) add: name.
					ksDisabled ifNotNil: [ ksDisabled remove: name ifAbsent: [ ] ] ] ]
]

{ #category : 'writing' }
KSStruct >> ksAssigned: name [

	^ ksAssigned isNotNil and: [ ksAssigned includes: name ]
]

{ #category : 'writing' }
KSStruct >> ksBuild: values arguments: arguments [

	self ksStream: (KSStream on: #[  ]) parent: nil root: self.
	self ksInitializeArguments: arguments.
	self ksFill: values depth: 1
]

{ #category : 'writing' }
KSStruct >> ksByteOrder [

	^ ksLittleEndian
]

{ #category : 'writing' }
KSStruct >> ksBytes [

	^ self ksBytesOfSize: nil
]

{ #category : 'writing' }
KSStruct >> ksBytesOfSize: length [

	^ [ KSWriter new bytesOf: self size: length ]
		  on: Error
		  do: [ :error |
				  (error isKindOf: KSConsistencyError) ifTrue: [ error pass ].
				  KSConsistencyError new
					  path: self ksPath location: self ksTypeName reason: error description;
					  signal ]
]

{ #category : 'writing' }
KSStruct >> ksChanged [

	| node |
	node := self.
	[ node ksOwner isNotNil ] whileTrue: [
			node ksOwner ksKeepInstance: node ksOwnerField.
			node := node ksOwner ].
	node ksInvalidate: IdentitySet new
]

{ #category : 'writing' }
KSStruct >> ksCheck [

	self ksBytes
]

{ #category : 'writing' }
KSStruct >> ksCheckOwner [
	"An earlier edit may have replaced this field or cleared a lazy view."

	| value |
	ksOwner ifNil: [ ^ self ].
	ksOwner ksCheckOwner.
	(ksOwner ksHasRead: ksOwnerField) ifTrue: [
		value := ksOwner at: ksOwnerField.
		ksOwnerIndex ifNotNil: [ value := value at: ksOwnerIndex + 1 ifAbsent: [ nil ] ].
		value == self ifTrue: [ ^ self ] ].
	self ksReject: 'stale record, fetch the field again' at: (ksOwner ksFieldNamed: ksOwnerField)
]

{ #category : 'writing' }
KSStruct >> ksChooseEndian [
	"A generated type with a dynamic byte order overrides this."

	^ ksLittleEndian
]

{ #category : 'writing' }
KSStruct >> ksClearComputed: layout [

	layout do: [ :field | (field at: #kind) = #computed ifTrue: [ self ksSet: (field at: #name) to: nil ] ]
]

{ #category : 'writing' }
KSStruct >> ksDestinationFor: field [

	^ (field at: #io ifAbsent: [ nil ]) ifNil: [ ksStream ] ifNotNil: [ :expr | self ksEvaluate: expr item: nil ]
]

{ #category : 'writing' }
KSStruct >> ksDisable: name [

	| field |
	self ksCheckOwner.
	field := self ksFieldNamed: name.
	(field at: #kind) = #instance ifFalse: [ self ksReject: 'only a parse instance can be disabled' at: field ].
	(ksDisabled ifNil: [ ksDisabled := Set new ]) add: name.
	ksAssigned ifNotNil: [ ksAssigned remove: name ifAbsent: [ ] ].
	self ksSet: name to: nil.
	self ksChanged
]

{ #category : 'writing' }
KSStruct >> ksDisabled: name [

	^ ksDisabled isNotNil and: [ ksDisabled includes: name ]
]

{ #category : 'writing' }
KSStruct >> ksDuring: field index: index do: block [

	| previous previousIndex |
	previous := ksField.
	previousIndex := ksIndex.
	ksField := field at: #name.
	ksIndex := index.
	^ [
		  [ block value ]
			  on: Error
			  do: [ :error |
					  (error isKindOf: KSConsistencyError) ifTrue: [ error pass ].
					  self ksReject: error description at: field ] ] ensure: [
			  ksField := previous.
			  ksIndex := previousIndex ]
]

{ #category : 'writing' }
KSStruct >> ksEditCopy [
	"Take an independent snapshot of the original input, with fresh lazy caches."

	^ self ksIdentity newStruct
		  ksArguments: self ksParameters;
		  ksReadFrom: (self ksInput: ksStream contents session: KSReadSession new);
		  yourself
]

{ #category : 'writing' }
KSStruct >> ksElement: value field: field depth: depth source: source [

	| reader child type slice |
	value isDictionary ifFalse: [
			(value isKindOf: KSStruct) ifTrue: [ self ksReject: 'give nested fields as a dictionary' at: field ].
			^ value ].
	reader := self ksSelected: (field at: #reader).
	type := reader at: #type ifAbsent: [ self ksReject: 'expected a scalar' at: field ].
	child := (type ifNil: [ KSStruct named: (reader at: #opaque) ]) newStruct.
	slice := source isNotNil and: [ reader includesKey: #size ].
	child
		ksOwner: self field: ksField index: ksIndex;
		ksStream: (slice
				 ifTrue: [ self ksSlice: source reader: reader ]
				 ifFalse: [ self ksStreamFor: reader child: child ])
		parent: (self ksParentFor: reader) root: (self ksRootFor: reader child: child);
		ksInitializeArguments: (self ksArgumentsFor: reader).
	slice ifTrue: [ child ksUseSource: child ksStream ].
	child
		ksFill: value depth: depth + 1;
		ksPrevious: nil.
	^ child
]

{ #category : 'writing' }
KSStruct >> ksElements: values field: field depth: depth [

	| result source |
	(values isSequenceable and: [ values isString not ]) ifFalse: [ self ksReject: 'expected a collection' at: field ].
	values size > 1000000 ifTrue: [ self ksReject: 'too many elements' at: field ].
	result := Array new: values size.
	source := (values anySatisfy: [ :each | each isDictionary ]) ifTrue: [ self ksPositionedSource: field ].
	values withIndexDo: [ :value :index |
			self ksDuring: field index: index - 1 do: [
					result at: index put: (self
							 ksElement: value
							 field: field
							 depth: depth
							 source: source) ] ].
	^ result
]

{ #category : 'writing' }
KSStruct >> ksEnumeration: enum [

	^ enum
]

{ #category : 'writing' }
KSStruct >> ksEvaluate: expression item: item [

	^ expression value: item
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

{ #category : 'writing' }
KSStruct >> ksFieldNamed: name [

	^ self ksLayout detect: [ :field | (field at: #name) = name ] ifNone: [ KeyNotFound signalFor: name in: self ]
]

{ #category : 'fields' }
KSStruct >> ksFieldNames [
	"Answer the names of all my fields, computed ones included, in the order of the description."

	^ self class ksSelectors keys
]

{ #category : 'writing' }
KSStruct >> ksFill: values depth: depth [

	| fields |
	depth > (ksStream session maximumDepth min: 256) ifTrue: [ KSLimitError signal: 'write nesting limit' ].
	fields := self ksLayout.
	values keysDo: [ :name | (self includesField: name) ifFalse: [ self ksUnknownField: name ] ].
	fields do: [ :field |
			| name |
			name := field at: #name.
			values
				at: name
				ifPresent: [ :value | self ksAssign: value field: field depth: depth ]
				ifAbsent: [ field at: #contents ifPresent: [ :bytes | self ksSupply: bytes for: field ] ] ]
]

{ #category : 'writing' }
KSStruct >> ksFrameAt: source reader: reader [

	| size start slice term pad |
	start := source position.
	term := reader at: #term.
	pad := reader at: #pad.
	(term isNotNil and: [ term allSatisfy: [ :each | each = pad ] ]) ifTrue: [ pad := nil ].
	size := (reader at: #rest)
		        ifTrue: [ source remaining ]
		        ifFalse: [
				        (reader at: #size)
					        ifNil: [
							        ^ source
								          substreamUpTo: term
								          include: (reader at: #include)
								          consume: (reader at: #consume)
								          eosError: false ]
					        ifNotNil: [ :expr | self ksEvaluate: expr item: nil ] ].
	(size isInteger and: [ size between: 0 and: 67108864 ]) ifFalse: [ self error: 'invalid size' ].
	slice := source
		         substream: (size min: source remaining)
		         strip: pad
		         upTo: term
		         include: (reader at: #include).
	source position: start + size.
	^ slice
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

{ #category : 'writing' }
KSStruct >> ksHasSourceFor: name [

	(self includesField: name) ifFalse: [ ^ false ].
	^ (self ksHasRead: name) or: [ self ksIsFresh not and: [ self ksInstanceNames includes: name ] ]
]

{ #category : 'writing' }
KSStruct >> ksIdentity [

	^ self class
]

{ #category : 'reading' }
KSStruct >> ksIndex [
	"Answer `_index`: which element of a repeated field is being read, from 0."

	^ ksIndex
]

{ #category : 'writing' }
KSStruct >> ksInheritSource: old [

	ksOriginalEnd := old ksOriginalEnd.
	ksUnterminated := old ksMissingTerminators
]

{ #category : 'writing' }
KSStruct >> ksInitializeArguments: arguments [

	| parameters |
	ksFresh := true.
	parameters := self ksLayout select: [ :field | (field at: #kind) = #parameter ].
	parameters size = arguments size ifFalse: [
			KSConsistencyError new
				path: self ksPath location: self ksTypeName , '/params' reason: 'wrong number of parameters';
				signal ].
	self ksArguments: arguments
]

{ #category : 'writing' }
KSStruct >> ksInput: bytes session: session [

	^ (KSStream on: bytes session: session)
		  resumeAtBit: self ksOriginalStart low: self ksStartLow;
		  yourself
]

{ #category : 'reading' }
KSStruct >> ksInstance: aName do: aBlock [
	"Answer the value of a computed field. This happens at any time, also while another field of mine is being read."

	| field index value |
	(self ksDisabled: aName) ifTrue: [ ^ nil ].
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

{ #category : 'writing' }
KSStruct >> ksInvalidate: visited [

	(visited includes: self) ifTrue: [ ^ self ].
	visited add: self.
	self ksLayout do: [ :field |
			| name kind |
			name := field at: #name.
			kind := field at: #kind.
			(kind = #computed or: [ kind = #instance and: [ (self ksAssigned: name) not ] ])
				ifTrue: [ self ksSet: name to: nil ]
				ifFalse: [ kind = #parameter ifFalse: [ self ksInvalidateValue: (self at: name) visited: visited ] ] ].
	self ksIsFresh ifTrue: [ self ksLayout do: [ :field | self ksRefreshConstant: field ] ]
]

{ #category : 'writing' }
KSStruct >> ksInvalidateValue: value visited: visited [

	(value isKindOf: KSStruct) ifTrue: [ ^ value ksInvalidate: visited ].
	(value isKindOf: KSRepeatedContents) ifTrue: [ ^ value writtenSize: nil ].
	(value isArray or: [ value isKindOf: OrderedCollection ]) ifTrue: [
		value do: [ :each | (each isKindOf: KSStruct) ifTrue: [ each ksInvalidate: visited ] ] ]
]

{ #category : 'writing' }
KSStruct >> ksIsFresh [

	^ ksFresh ifNil: [ false ]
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

{ #category : 'writing' }
KSStruct >> ksKeepInstance: name [

	(self ksInstanceNames includes: name) ifTrue: [ (ksAssigned ifNil: [ ksAssigned := Set new ]) add: name ]
]

{ #category : 'reading' }
KSStruct >> ksKeepPart [
	"A read stops while I am incomplete. Put me in my owner nevertheless, so that what was read can be looked at."

	ksOwner ifNil: [ ^ self ].
	ksOwner ksKeep: self.
	ksOwner ksKeepPart
]

{ #category : 'writing' }
KSStruct >> ksLayout [

	KSError signal: 'This type has no write layout. Regenerate the class or supply its layout.'
]

{ #category : 'reading' }
KSStruct >> ksLittleEndian: aBoolean [
	"Take the byte order that my container has chosen from the data. A type that says its own byte order ignores it."

	ksLittleEndian := aBoolean
]

{ #category : 'writing' }
KSStruct >> ksMissingTerminators [

	^ ksUnterminated ifNotNil: [ ksUnterminated copy ]
]

{ #category : 'writing' }
KSStruct >> ksNoteMissingTerminator [

	(ksUnterminated ifNil: [ ksUnterminated := Set new ]) add: (self ksSegment: ksField at: ksIndex)
]

{ #category : 'writing' }
KSStruct >> ksOriginalEnd [

	^ ksOriginalEnd
]

{ #category : 'writing' }
KSStruct >> ksOriginalStart [

	^ ksOriginalStart ifNil: [ 0 ]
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

{ #category : 'writing' }
KSStruct >> ksParameters [

	^ self ksLayout select: [ :field | (field at: #kind) = #parameter ] thenCollect: [ :field | self at: (field at: #name) ]
]

{ #category : 'structure' }
KSStruct >> ksParent [
	"Answer the structure that contains me, `_parent` in a description. It is nil for the top-level structure."

	ksStream ifNotNil: [ ksStream session noteParentAccess ].
	^ ksParent
]

{ #category : 'writing' }
KSStruct >> ksParentFor: reader [

	((reader at: #external) or: [ reader at: #noParent ]) ifTrue: [ ^ nil ].
	^ (reader at: #parent) ifNil: [ self ] ifNotNil: [ :expression | self ksEvaluate: expression item: nil ]
]

{ #category : 'writing' }
KSStruct >> ksPartialChild: part of: prior [
	"A failed validation may still identify the source slice. A position past the input has none."

	| child |
	child := part.
	[ child isNotNil and: [ child ksOwner ~~ prior ] ] whileTrue: [ child := child ksOwner ].
	(child isNil or: [ child ksOwnerField ~= ksField or: [ child ksOwnerIndex ~= ksIndex ] ]) ifTrue: [ ^ nil ].
	^ child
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

{ #category : 'writing' }
KSStruct >> ksPositionedSource: field [
	"Keep a separate cursor for repeated replacements. The caller may have changed the offset or the selected stream."

	| position stream |
	(field at: #kind) = #instance ifFalse: [ ^ nil ].
	position := field at: #position.
	position ifNil: [ ^ nil ].
	stream := (self ksDestinationFor: field) copy.
	stream size = 0 ifFalse: [ stream position: (self ksEvaluate: position item: nil) ].
	^ stream
]

{ #category : 'writing' }
KSStruct >> ksPrevious: aRecord [

	ksPrevious := aRecord
]

{ #category : 'writing' }
KSStruct >> ksPreviousChild [

	| prior old |
	prior := ksPrevious ifNil: [ self ].
	(prior ksHasSourceFor: ksField) ifFalse: [ ^ nil ].
	old := [ prior at: ksField ]
		       on: KSReadError
		       do: [ :error |
				       (error isKindOf: KSLimitError) ifTrue: [ error pass ].
				       ^ self ksPartialChild: error struct of: prior ].
	old ifNil: [ ^ nil ].
	ksIndex ifNotNil: [ old := old at: ksIndex + 1 ifAbsent: [ nil ] ].
	(old isKindOf: KSStruct) ifFalse: [ ^ nil ].
	^ old
]

{ #category : 'reading' }
KSStruct >> ksRead [

	| session outer depth |
	session := ksStream session.
	outer := session current.
	depth := session depth.
	session enter: self.
	ksOriginalStart := ksStream relativeBitOffset.
	self ksReadFields.
	ksOriginalEnd := ksStream position.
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

	ksStartLow := aStream pendingLow.
	self ksStream: aStream parent: nil root: self.
	self ksGuard: [ self ksRead ]
]

{ #category : 'places' }
KSStruct >> ksRecordsPositions [
	"Answer whether I know the place of my fields."

	^ false
]

{ #category : 'writing' }
KSStruct >> ksRefreshConstant: field [

	| name |
	((field includesKey: #contents) and: [ (field includesKey: #repeat) and: [ (field at: #condition) isNotNil ] ]) ifFalse: [
		^ self ].
	name := field at: #name.
	((self ksHasRead: name) and: [ ((self at: name) isKindOf: KSRepeatedContents) not ]) ifTrue: [ ^ self ].
	self ksSet: name to: nil.
	self ksSupply: (field at: #contents) for: field
]

{ #category : 'writing' }
KSStruct >> ksReject: reason at: field [

	^ KSConsistencyError new
		  path: self ksPath location: (field at: #location) reason: reason;
		  signal
]

{ #category : 'writing' }
KSStruct >> ksReplace: file with: bytes [
	"Rename a closed sibling in one operation. A store which cannot replace fails without deleting the original."

	| temporary |
	temporary := file parent / ('ks-' , UUID new asString).
	temporary exists ifTrue: [ KSDestinationError signal: 'temporary name already exists' ].
	[
		temporary binaryWriteStreamDo: [ :out |
				self ksTransfer: bytes to: out.
				out flush ].
		temporary size = bytes size ifFalse: [ KSDestinationError signal: 'short file write' ].
		file fileSystem store rename: temporary path to: file path.
		temporary exists ifTrue: [ KSDestinationError signal: 'cannot replace destination' ] ] ensure: [ temporary ensureDelete ].
	^ bytes size
]

{ #category : 'structure' }
KSStruct >> ksRoot [
	"Answer the top-level structure: `_root` in a description. It is nil in a type that another file takes from inside a description, since the top-level type is not there."

	^ ksRoot
]

{ #category : 'writing' }
KSStruct >> ksRootFor: reader child: child [

	(reader at: #external) ifFalse: [ ^ ksRoot ].
	(reader at: #root) ifTrue: [ ^ child ].
	^ nil
]

{ #category : 'private' }
KSStruct >> ksSegment: aName at: anIndex [

	anIndex ifNil: [ ^ aName ].
	^ String streamContents: [ :out |
			  out << aName << $[.
			  out print: anIndex.
			  out << $] ]
]

{ #category : 'writing' }
KSStruct >> ksSelected: reader [

	| key |
	(reader at: #kind) = #switch ifFalse: [ ^ reader ].
	key := self ksEvaluate: (reader at: #on) item: nil.
	(reader at: #cases) do: [ :pair | (self ksEvaluate: pair first item: nil) = key ifTrue: [ ^ pair last ] ].
	^ reader at: #default
]

{ #category : 'writing' }
KSStruct >> ksSet: name to: value [

	self instVarNamed: (self class ksSelectors at: name) put: value
]

{ #category : 'writing' }
KSStruct >> ksSlice: source reader: reader [
	"Use only bytes at the destination. A slice beyond the end starts empty."

	| slice args |
	source atEnd ifTrue: [ ^ source streamOnUnpacked: #[  ] ].
	slice := self ksFrameAt: source reader: reader.
	((reader includesKey: #process) and: [ slice atEnd not ]) ifFalse: [ ^ slice ].
	slice size > 67108864 ifTrue: [ self error: 'source exceeds write limit' ].
	args := (reader at: #keys) collect: [ :expr | self ksEvaluate: expr item: nil ].
	^ [
		  slice streamOnUnpacked: (KSProcess
				   decode: slice contents
				   name: (reader at: #process)
				   arguments: args
				   session: source session) ]
		  on: KSReadError
		  do: [ :error |
				  (error isKindOf: KSLimitError) ifTrue: [ error pass ].
				  slice streamOnUnpacked: #[  ] ]
]

{ #category : 'accessing' }
KSStruct >> ksSpanOf: aName [
	"Answer the place of a field in the data, or nil when it is not known. Only the interpreter keeps the places."

	^ nil
]

{ #category : 'writing' }
KSStruct >> ksStartLow [

	^ ksStartLow ifNil: [ 0 ]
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

{ #category : 'writing' }
KSStruct >> ksStreamFor: reader child: child [
	"Carry the source down through nested replacements while filling the dictionary."

	| old |
	old := self ksPreviousChild.
	child ksPrevious: old.
	old ifNotNil: [ child ksInheritSource: old ].
	(reader includesKey: #size) ifFalse: [ ^ self ksDestinationFor: (self ksFieldNamed: ksField) ].
	(old isNotNil and: [ old ksStream ~~ old ksOwner ksStream ]) ifTrue: [ ^ old ksStream copy ].
	^ KSStream
		  on: #[  ]
		  from: 0
		  to: 0
		  session: ksStream session
]

{ #category : 'writing' }
KSStruct >> ksSupplies: field repeat: repeat [

	| condition |
	condition := field at: #condition.
	condition ifNil: [ ^ true ].
	repeat ifNil: [ ^ false ].
	"An incomplete prefix can still be filled in by the caller."
	^ [ KSWriter new evaluate: condition before: field of: self ]
		  on: KSConsistencyError
		  do: [ :ignored | false ]
]

{ #category : 'writing' }
KSStruct >> ksSupply: bytes for: field [
	"Expose counted constants to constructor expressions without allocating the repetitions."

	| value name repeat |
	name := field at: #name.
	repeat := field at: #repeat ifAbsent: [ nil ].
	(self ksSupplies: field repeat: repeat) ifFalse: [ ^ self ].
	value := repeat ifNil: [ bytes copy ] ifNotNil: [
			         repeat first = #count ifFalse: [ ^ self ].
			         KSRepeatedContents new
				         bytes: bytes
				         count: [ self ksGuard: [ KSWriter new evaluate: repeat last before: field of: self ] ] ].
	self ksSet: name to: value.
	(field at: #kind) = #instance ifTrue: [ self ksKeepInstance: name ]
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

{ #category : 'writing' }
KSStruct >> ksTransfer: bytes to: stream [

	| start |
	start := stream position.
	stream nextPutAll: bytes.
	stream position - start = bytes size ifFalse: [ KSDestinationError signal: 'short write' ].
	^ bytes size
]

{ #category : 'structure' }
KSStruct >> ksTypeName [
	"Answer the name of my type in the description."

	^ self class ksyId ifNil: [ self class name asString ]
]

{ #category : 'writing' }
KSStruct >> ksUnknownField: name [

	| location path |
	path := name.
	location := self ksTypeName.
	ksOwner ifNotNil: [
			path := '{1}.{2}' format: {
					        self ksPath.
					        name }.
			location := (ksOwner ksFieldNamed: ksOwnerField) at: #location ].
	KSConsistencyError new
		path: path location: location reason: 'unknown field';
		signal
]

{ #category : 'writing' }
KSStruct >> ksUseSource: stream [
	"An invalid old record can still supply gaps and original substreams."

	| old |
	stream atEnd ifTrue: [ ^ self ].
	old := self ksIdentity newStruct.
	old ksArguments: self ksParameters.
	old ksOwner: ksOwner field: ksOwnerField index: ksOwnerIndex.
	old ksLittleEndian: ksOwner ksByteOrder.
	old ksStream: stream copy parent: ksParent root: ksRoot.
	[ old ksGuard: [ old ksRead ] ]
		on: KSReadError
		do: [ :error |
				(error isKindOf: KSLimitError) ifTrue: [ error pass ].
				ksPrevious := old.
				ksOriginalEnd := old ksStream position.
				^ self ].
	ksPrevious := old.
	self ksInheritSource: old
]

{ #category : 'writing' }
KSStruct >> ksValidate: rules item: item [

	rules do: [ :rule | rule value: item ]
]

{ #category : 'reading' }
KSStruct >> ksValueOf: aField [
	"Answer my value of a KSField of another type. A cast can lead here: what counts is the name."

	^ self at: aField name ifAbsent: [
			  KSEvaluationError signal:
				  (String streamContents: [ :stream | stream << 'the type ' << self ksTypeName << ' has no field ' << aField name ]) ]
]

{ #category : 'writing' }
KSStruct >> ksWasUnterminated [

	^ ksUnterminated isNotNil and: [ ksUnterminated includes: (self ksSegment: ksField at: ksIndex) ]
]

{ #category : 'writing' }
KSStruct >> ksWriteFile: file [

	| bytes |
	bytes := self ksBytes.
	^ [ self ksReplace: file asFileReference resolve with: bytes ]
		  on: Error
		  do: [ :error | KSDestinationError signal: error description ]
]

{ #category : 'writing' }
KSStruct >> ksWriteOn: stream [
	"Use a binary stream with a position. The caller owns and closes it."

	| bytes |
	bytes := self ksBytes.
	^ [ self ksTransfer: bytes to: stream ]
		  on: Error
		  do: [ :error | KSDestinationError signal: error description ]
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
