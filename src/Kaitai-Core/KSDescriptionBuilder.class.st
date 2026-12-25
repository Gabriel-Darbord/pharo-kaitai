"
I make KSTypeSpecs from the YAML of a description. I check its form: which keys there are and what they hold. What the names stand for is checked later, when all files are there.
"
Class {
	#name : 'KSDescriptionBuilder',
	#superclass : 'Object',
	#instVars : [
		'fileName',
		'problems',
		'library',
		'imports'
	],
	#category : 'Kaitai-Core-Loading',
	#package : 'Kaitai-Core',
	#tag : 'Loading'
}

{ #category : 'instance creation' }
KSDescriptionBuilder class >> languageVersion [
	"Answer the version of Kaitai Struct whose language I read. A description can ask for a newer one with `ks-version`."

	^ #( 0 11 )
]

{ #category : 'instance creation' }
KSDescriptionBuilder class >> library: aDictionary problems: aProblemList [
	"Answer a builder for one file. aDictionary will have the top-level types of all files by name."

	^ self new setLibrary: aDictionary problems: aProblemList
]

{ #category : 'building fields' }
KSDescriptionBuilder >> addField: aField to: aTypeSpec [

	(aTypeSpec fieldNamed: aField name) ifNotNil: [ :other |
			^ problems add: (KSProblem
					   error:
					   (String streamContents: [ :stream |
						    stream << 'the name ' << aField name printString << ' is used already at ' << other namePath ])
					   at: aField namePath
					   in: fileName) ].
	aTypeSpec addField: aField
]

{ #category : 'building' }
KSDescriptionBuilder >> build: aSection [
	"Answer the KSTypeSpec of a whole file, or nil when it is no description. Problems are in my list."

	fileName := aSection fileName.
	^ aSection guard: [
			  | id |
			  aSection beMap.
			  (aSection includes: 'meta') ifFalse: [ aSection fail: 'expected the key `meta`' ].
			  id := (aSection at: 'meta') guard: [ :meta |
					        meta beMap.
					        (meta includes: 'id') ifFalse: [ meta fail: 'expected the key `id`' ].
					        (meta at: 'id') identifier ].
			  id ifNotNil: [ self buildType: aSection named: id owner: nil ] ]
]

{ #category : 'building fields' }
KSDescriptionBuilder >> buildComputedField: aSection named: aName of: aTypeSpec [

	aSection allowKeys: #( 'doc' 'doc-ref' 'enum' 'if' 'value' ).
	^ (self
		   set: aName
		   andDocsFrom: aSection
		   to: KSComputedField new
		   of: aTypeSpec)
		  expression: (aSection at: 'value') expression
		  enumName: (aSection at: 'enum' do: [ :each | each typeName ])
		  condition: (aSection at: 'if' do: [ :each | each expression ]);
		  yourself
]

{ #category : 'building fields' }
KSDescriptionBuilder >> buildDataField: aField from: aSection otherKeys: aCollection [

	| repetition reader |
	repetition := self repetitionFrom: aSection.
	aSection allowKeys: (self keysFor: aSection) , aCollection.
	reader := self readerFrom: aSection for: aField owner.
	aSection at: 'enum' do: [ :each | reader := KSEnumReader new setReader: reader enumName: each typeName ].
	aField
		reader: reader;
		repetition: repetition;
		condition: (aSection at: 'if' do: [ :each | each expression ]);
		rules: (self rulesFrom: aSection)
]

{ #category : 'building types' }
KSDescriptionBuilder >> buildEndian: aSection [

	aSection node isMap ifFalse: [
			aSection node isScalar ifFalse: [ aSection failExpecting: '`le`, `be` or a map with `switch-on` and `cases`' ].
			^ self endianFrom: aSection ].
	self checkSwitch: aSection.
	^ KSEndianSwitch expression: (aSection at: 'switch-on') expression cases: (Array streamContents: [ :out |
				   (aSection at: 'cases') entriesDo: [ :key :each |
						   out nextPut: (key text = '_'
								    ifTrue: [ nil ]
								    ifFalse: [ each keyExpression: key ]) -> (self endianFrom: each) ] ])
]

{ #category : 'building types' }
KSDescriptionBuilder >> buildEnums: aSection for: aTypeSpec [

	self eachEntryOf: aSection do: [ :name :each |
			| spec members docs names |
			spec := KSEnumSpec new setName: name path: each path owner: aTypeSpec.
			members := OrderedCollection new.
			docs := Dictionary new.
			names := Dictionary new.
			each entriesDo: [ :key :member |
					member guard: [
							| id |
							key value isInteger ifFalse: [ member fail: 'expected an integer as key, found ' , key kind ].
							id := self memberNameFrom: member.
							names at: id ifPresent: [ :other |
								member fail:
									(String streamContents: [ :stream | stream << 'the name ' << id printString << ' is used already at ' << other ]) ].
							names at: id put: member path.
							members add: key value -> id.
							(self docIn: member) ifNotNil: [ :doc | docs at: id put: doc ] ] ].
			spec setMembers: members docs: docs.
			aTypeSpec enums at: name put: spec ]
]

{ #category : 'building fields' }
KSDescriptionBuilder >> buildFieldsOf: aTypeSpec from: aSection [

	aTypeSpec
		setParameters: (self fieldsFrom: aSection at: 'params' do: [ :each :index | self buildParameter: each of: aTypeSpec ]);
		setSeq: (self fieldsFrom: aSection at: 'seq' do: [ :each :index | self buildSeqField: each index: index of: aTypeSpec ]).
	aSection at: 'instances' do: [ :section |
			aTypeSpec setInstances: (Array streamContents: [ :out |
					 self eachEntryOf: section do: [ :name :each | out nextPut: (self buildInstance: each named: name of: aTypeSpec) ] ]) ].
	aTypeSpec parameters , aTypeSpec seq , aTypeSpec instances do: [ :each | self addField: each to: aTypeSpec ]
]

{ #category : 'building fields' }
KSDescriptionBuilder >> buildInstance: aSection named: aName of: aTypeSpec [

	| field |
	(aSection includes: 'value') ifTrue: [ ^ self buildComputedField: aSection named: aName of: aTypeSpec ].
	field := self
		         set: aName
		         andDocsFrom: aSection
		         to: KSPlacedField new
		         of: aTypeSpec.
	field position: (aSection at: 'pos' do: [ :each | each expression ]) io: (aSection at: 'io' do: [ :each | each expression ]).
	self buildDataField: field from: aSection otherKeys: #( 'pos' 'io' ).
	^ field
]

{ #category : 'building types' }
KSDescriptionBuilder >> buildMeta: aSection for: aTypeSpec [

	aSection allowKeys:
		#( 'application' 'bit-endian' 'encoding' 'endian' 'file-extension' 'id' 'imports' 'ks-debug' 'ks-opaque-types' 'ks-version'
		   'ks-zero-copy-substream' 'license' 'tags' 'title' 'xref' ).
	aSection at: 'ks-version' do: [ :each | self checkVersion: each ].
	aSection at: 'endian' do: [ :each | aTypeSpec endian: (self buildEndian: each) ].
	aSection at: 'bit-endian' do: [ :each | aTypeSpec bitEndian: (self endianFrom: each) ].
	aSection at: 'encoding' do: [ :each | aTypeSpec encoding: (self encodingFrom: each) ].
	aSection at: 'ks-opaque-types' do: [ :each | aTypeSpec allowsOpaqueTypes: each boolean ].
	aSection at: 'imports' do: [ :each |
			imports := each items.
			imports do: [ :import | import text ] ]
]

{ #category : 'building fields' }
KSDescriptionBuilder >> buildParameter: aSection of: aTypeSpec [

	| type |
	aSection allowKeys: #( 'doc' 'doc-ref' 'enum' 'id' 'type' ).
	(aSection includes: 'id') ifFalse: [ aSection fail: 'expected the key `id`' ].
	type := (aSection at: 'type' do: [ :each | each typeName ]) ifNil: [
		        (KSExpressionParser parseTypeName: 'bytes') path: aSection path ].
	^ (self
		   set: (aSection at: 'id') identifier
		   andDocsFrom: aSection
		   to: KSParameter new
		   of: aTypeSpec)
		  setTypeName: type enumName: (aSection at: 'enum' do: [ :each | each typeName ]);
		  yourself
]

{ #category : 'building fields' }
KSDescriptionBuilder >> buildSeqField: aSection index: anInteger of: aTypeSpec [

	| name field |
	name := aSection at: 'id' do: [ :id | id identifier ].
	field := self
		         set: (name ifNil: [ '_unnamed' , anInteger printString ])
		         andDocsFrom: aSection
		         to: KSDataField new
		         of: aTypeSpec.
	self buildDataField: field from: aSection otherKeys: #(  ).
	^ field
]

{ #category : 'building types' }
KSDescriptionBuilder >> buildType: aSection named: aName owner: aTypeSpec [

	| spec |
	spec := KSTypeSpec new
		        setName: aName
		        path: aSection path
		        fileName: fileName
		        owner: aTypeSpec
		        library: library.
	aSection guard: [ aSection allowKeys: #( 'doc' 'doc-ref' 'enums' 'instances' 'meta' 'params' 'seq' 'to-string' 'types' ) ].
	spec doc: (self docIn: aSection) ref: (self docRefIn: aSection).
	aSection at: 'meta' do: [ :meta | meta guard: [ self buildMeta: meta for: spec ] ].
	aSection at: 'to-string' do: [ :title | title guard: [ spec titleExpression: title expression ] ].
	aSection at: 'enums' do: [ :section | self buildEnums: section for: spec ].
	self buildFieldsOf: spec from: aSection.
	aSection at: 'types' do: [ :section |
		self eachEntryOf: section do: [ :name :type | spec types at: name put: (self buildType: type named: name owner: spec) ] ].
	^ spec
]

{ #category : 'building readers' }
KSDescriptionBuilder >> bytesReaderFrom: aSection [

	| frame |
	frame := self frameFrom: aSection terminator: nil.
	frame ifNil: [ aSection fail: 'expected one of the keys `size`, `size-eos` and `terminator`' ].
	^ KSBytesReader new
		  frame: frame process: (self processFrom: aSection);
		  yourself
]

{ #category : 'building types' }
KSDescriptionBuilder >> checkSwitch: aSection [

	aSection allowKeys: #( 'cases' 'switch-on' ).
	#( 'switch-on' 'cases' ) do: [ :each |
			(aSection includes: each) ifFalse: [
				aSection fail: (String streamContents: [ :stream | stream << 'expected the key `' << each << '`' ]) ] ].
	(aSection at: 'cases') beMap
]

{ #category : 'building types' }
KSDescriptionBuilder >> checkVersion: aSection [
	"Without quotes, YAML reads 0.10 as the number 0.1."

	| version numbers |
	aSection node isScalar ifFalse: [ ^ aSection failExpecting: 'a version' ].
	version := aSection node value asString.
	(version matchesRegex: '(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(\.(0|[1-9][0-9]*))?') ifFalse: [
		^ aSection failExpecting: 'a version such as 0.11' ].
	numbers := (version substrings: '.') collect: [ :each | each asInteger ].
	(self is: self class languageVersion before: numbers) ifTrue: [
			^ aSection fail: (String streamContents: [ :stream |
						   stream << 'the description needs Kaitai Struct ' << version << ', but this is '
						   << ('.' join: (self class languageVersion collect: [ :each | each printString ])) ]) ].
	(self is: numbers before: #( 0 6 )) ifTrue: [ ^ aSection failExpecting: 'the version 0.6 or a later one' ]
]

{ #category : 'building fields' }
KSDescriptionBuilder >> contentsFrom: aSection [
	"Answer the bytes of `contents`: a text in UTF-8, or a list of texts and bytes."

	aSection node isSequence ifTrue: [
			^ ByteArray streamContents: [ :out |
					  aSection items do: [ :each |
							  each node isText
								  ifTrue: [ out nextPutAll: each node text utf8Encoded ]
								  ifFalse: [ out nextPut: each byte ] ] ] ].
	aSection node isText ifFalse: [ ^ aSection failExpecting: 'a text or a list of texts and bytes' ].
	^ aSection node text utf8Encoded
]

{ #category : 'building types' }
KSDescriptionBuilder >> docIn: aSection [

	^ aSection at: 'doc' do: [ :doc |
			  doc node isScalar
				  ifTrue: [ doc node text ]
				  ifFalse: [ nil ] ]
]

{ #category : 'building types' }
KSDescriptionBuilder >> docRefIn: aSection [
	"Answer the references as one text, one on each line."

	^ aSection at: 'doc-ref' do: [ :ref |
			  ref node isSequence
				  ifTrue: [ Character cr asString join: (ref node items collect: [ :each | each text asString ]) ]
				  ifFalse: [
						  ref node isScalar
							  ifTrue: [ ref node text ]
							  ifFalse: [ nil ] ] ]
]

{ #category : 'building types' }
KSDescriptionBuilder >> eachEntryOf: aSection do: aBlock [
	"Evaluate aBlock with every name in a map and the section below it, which has to be a map too."

	aSection guard: [
			aSection entriesDo: [ :key :each |
					each guard: [
							each checkName: key text.
							each beMap.
							aBlock value: key text value: each ] ] ]
]

{ #category : 'building types' }
KSDescriptionBuilder >> encodingFrom: aSection [
	"Answer the name of an encoding, and warn when it is not the usual one."

	| name canonical |
	name := aSection text.
	canonical := KSEncoding canonicalNameOf: name.
	canonical
		ifNil: [ aSection warn: (String streamContents: [ :stream | stream << 'the encoding ' << name printString << ' is unknown' ]) ]
		ifNotNil: [ canonical = name ifFalse: [ aSection warn: 'the usual name of this encoding is ' , canonical printString ] ].
	^ name
]

{ #category : 'building types' }
KSDescriptionBuilder >> endianFrom: aSection [

	(aSection node isScalar and: [ #( 'le' 'be' ) includes: aSection node text ]) ifFalse: [
		^ aSection failExpecting: '`le` or `be`' ].
	^ aSection node text asSymbol
]

{ #category : 'building fields' }
KSDescriptionBuilder >> fieldsFrom: aSection at: aKey do: aBlock [

	^ (aSection at: aKey do: [ :section |
			   section guard: [
					   (section items collectWithIndex: [ :each :index |
							    each guard: [
									    each beMap.
									    aBlock value: each value: index - 1 ] ]) asArray copyWithout: nil ] ]) ifNil: [ #(  ) ]
]

{ #category : 'building readers' }
KSDescriptionBuilder >> frameFrom: aSection terminator: aByteArray [
	"Answer which bytes a field takes, or nil when it does not say. aByteArray is the terminator that its type already has, or nil."

	| frame terminator takesRest |
	takesRest := (aSection at: 'size-eos' do: [ :each | each boolean ]) == true.
	terminator := (aSection at: 'terminator' do: [ :each | ByteArray with: each byte ]) ifNil: [ aByteArray ].
	(takesRest and: [ aSection includes: 'size' ]) ifTrue: [ aSection fail: 'expected only one of the keys `size` and `size-eos`' ].
	(takesRest or: [ terminator isNotNil or: [ aSection includes: 'size' ] ]) ifFalse: [ ^ nil ].
	frame := KSFrame new.
	takesRest ifTrue: [ frame takeRest ].
	aSection at: 'size' do: [ :each | frame size: each expression ].
	aSection at: 'pad-right' do: [ :each | frame padByte: each byte ].
	^ frame
		  terminator: terminator
		  include: (aSection at: 'include' do: [ :each | each boolean ]) == true
		  consume: (aSection at: 'consume' do: [ :each | each boolean ]) ~~ false
		  eosError: (aSection at: 'eos-error' do: [ :each | each boolean ]) ~~ false;
		  yourself
]

{ #category : 'accessing' }
KSDescriptionBuilder >> imports [
	"Answer the sections that name the files to import."

	^ imports
]

{ #category : 'building types' }
KSDescriptionBuilder >> is: numbers before: others [
	"Answer whether a version is older than another. Numbers that are left out are 0."

	1 to: (numbers size max: others size) do: [ :index |
			| one other |
			one := numbers at: index ifAbsent: [ 0 ].
			other := others at: index ifAbsent: [ 0 ].
			one = other ifFalse: [ ^ one < other ] ].
	^ false
]

{ #category : 'building fields' }
KSDescriptionBuilder >> keysFor: aSection [
	"Answer the keys a field may have. Those that say how many bytes it takes are not for numbers."

	| keys typeName |
	keys := OrderedCollection withAll:
		        #( 'consume' 'doc' 'doc-ref' 'enum' 'eos-error' 'id' 'if' 'include' 'repeat' 'terminator' 'type' 'valid' ).
	aSection at: 'repeat' do: [ :each | (#( 'expr' 'until' ) includes: each text) ifTrue: [ keys add: 'repeat-' , each text ] ].
	typeName := aSection at: 'type' do: [ :each |
			            each node isMap
				            ifTrue: [ nil ]
				            ifFalse: [
						            each node isScalar ifFalse: [ each failExpecting: 'the name of a type or a map with `switch-on`' ].
						            each typeName ] ].
	(typeName isNotNil and: [ typeName builtInSizeInBits isNotNil ]) ifTrue: [ ^ keys ].
	keys addAll: #( 'pad-right' 'size' 'size-eos' ).
	(typeName isNotNil and: [ typeName isText ]) ifTrue: [
			keys add: 'encoding'.
			^ keys ].
	keys addAll: #( 'contents' 'parent' 'process' ).
	(typeName isNil and: [ aSection includes: 'type' ]) ifTrue: [ keys add: 'encoding' ].
	^ keys
]

{ #category : 'building types' }
KSDescriptionBuilder >> memberNameFrom: aSection [

	aSection node isMap ifFalse: [
			(aSection node isScalar and: [ aSection node isNull not ]) ifFalse: [
				aSection failExpecting: 'the name of a member or a map with `id`' ].
			^ aSection checkName: aSection node text ].
	aSection allowKeys: #( 'doc' 'doc-ref' 'id' ).
	(aSection includes: 'id') ifFalse: [ aSection fail: 'expected the key `id`' ].
	^ (aSection at: 'id') identifier
]

{ #category : 'building readers' }
KSDescriptionBuilder >> numberReaderFor: aTypeName at: aSection for: aTypeSpec [

	| endian |
	endian := aTypeName endianSuffix ifNil: [ aTypeSpec endian ].
	(endian isNil and: [ aTypeName byteSize > 1 ]) ifTrue: [
			aSection fail: (String streamContents: [ :stream |
					 stream << 'the type ' << aTypeName printString << ' needs a byte order: expected `endian` in `meta`' ]) ].
	^ KSNumberReader new
		  setTypeName: aTypeName isBigEndian: (endian isSymbol
				   ifTrue: [ endian == #be ]
				   ifFalse: [
						   aTypeName byteSize = 1
							   ifTrue: [ true ]
							   ifFalse: [ nil ] ]);
		  yourself
]

{ #category : 'building readers' }
KSDescriptionBuilder >> processFrom: aSection [

	^ aSection at: 'process' do: [ :each |
			  KSProcessCall new
				  setTypeName: (each parse: [ KSExpressionParser parseProcess: each text ]) path: each path;
				  yourself ]
]

{ #category : 'building readers' }
KSDescriptionBuilder >> readerFrom: aSection for: aTypeSpec [

	(aSection includes: 'contents') ifTrue: [
			| size |
			size := (self contentsFrom: (aSection at: 'contents')) size.
			^ KSBytesReader new
				  frame: (KSFrame new
						   size: ((KSLiteral value: size) path: aSection path);
						   yourself)
				  process: (self processFrom: aSection);
				  yourself ].
	(aSection includes: 'type') ifFalse: [ ^ self bytesReaderFrom: aSection ].
	^ aSection at: 'type' do: [ :type |
			  type node isMap
				  ifTrue: [ self switchReaderFrom: aSection type: type for: aTypeSpec ]
				  ifFalse: [ self readerFrom: aSection type: type for: aTypeSpec ] ]
]

{ #category : 'building readers' }
KSDescriptionBuilder >> readerFrom: aSection type: aTypeSection for: aTypeSpec [
	"Answer the reader for a type that is written in aTypeSection. All other keys are in aSection."

	| typeName |
	typeName := aTypeSection typeName.
	typeName isArray ifTrue: [ aTypeSection fail: 'a list is read with `repeat`' ].
	typeName isText ifTrue: [ ^ self textReaderFrom: aSection type: typeName for: aTypeSpec ].
	typeName bitWidth ifNotNil: [ :width |
			^ KSBitsReader new
				  setWidth: width isBigEndian: (typeName endianSuffix ifNil: [ aTypeSpec bitEndian ]) == #be;
				  yourself ].
	typeName byteSize ifNotNil: [ ^ self numberReaderFor: typeName at: aTypeSection for: aTypeSpec ].
	^ self structReaderFrom: aSection type: typeName
]

{ #category : 'building fields' }
KSDescriptionBuilder >> repetitionFrom: aSection [

	^ aSection at: 'repeat' do: [ :section |
			  | kind |
			  kind := section node isScalar
				          ifTrue: [ section node text ]
				          ifFalse: [ '' ].
			  kind = 'eos'
				  ifTrue: [ KSRepeatToEnd new ]
				  ifFalse: [
						  | repetition key |
						  repetition := kind = 'expr'
							                ifTrue: [ KSRepeatCount new ]
							                ifFalse: [
									                kind = 'until'
										                ifTrue: [ KSRepeatUntil new ]
										                ifFalse: [ section failExpecting: '`eos`, `expr` or `until`' ] ].
						  key := 'repeat-' , kind.
						  (aSection includes: key) ifFalse: [
							  section fail: (String streamContents: [ :stream | stream << '`repeat: ' << kind << '` needs the key `' << key << '`' ]) ].
						  repetition expression: (aSection at: key) expression ] ]
]

{ #category : 'building fields' }
KSDescriptionBuilder >> ruleFrom: aSection named: aKey for: aFieldSection [

	aKey = 'any-of' ifTrue: [
		^ KSRule selector: #validate:anyOf: expressions: (aSection items collect: [ :each | each expression ]) path: aSection path ].
	aKey = 'in-enum' ifTrue: [
			aSection boolean ifFalse: [ aSection failExpecting: '`true`, or no key `valid`' ].
			(aFieldSection includes: 'enum') ifFalse: [ aSection fail: '`in-enum` needs the key `enum` in the field' ].
			^ KSRule selector: #validateInEnum: expressions: #(  ) path: aSection path ].
	^ KSRule
		  selector: (Dictionary new
				   at: 'eq' put: #validate:equals:;
				   at: 'min' put: #validate:atLeast:;
				   at: 'max' put: #validate:atMost:;
				   at: 'expr' put: #validate:when:expression:;
				   at: aKey)
		  expressions: { aSection expression }
		  path: aSection path
]

{ #category : 'building fields' }
KSDescriptionBuilder >> rulesFrom: aSection [

	| rules |
	rules := OrderedCollection new.
	aSection at: 'contents' do: [ :each |
			rules add: (KSRule
					 selector: #validate:equals:
					 expressions: { ((KSLiteral value: (self contentsFrom: each)) path: each path) }
					 path: each path) ].
	aSection at: 'valid' do: [ :valid |
			valid node isMap
				ifFalse: [ rules add: (KSRule selector: #validate:equals: expressions: { valid expression } path: valid path) ]
				ifTrue: [
						valid allowKeys: #( 'any-of' 'eq' 'expr' 'in-enum' 'max' 'min' ).
						valid entriesDo: [ :key :each | rules add: (self ruleFrom: each named: key text for: aSection) ] ] ].
	^ rules asArray
]

{ #category : 'building fields' }
KSDescriptionBuilder >> set: aName andDocsFrom: aSection to: aField of: aTypeSpec [

	aField
		setName: aName path: aSection path owner: aTypeSpec;
		doc: (self docIn: aSection) ref: (self docRefIn: aSection).
	^ aField
]

{ #category : 'initialization' }
KSDescriptionBuilder >> setLibrary: aDictionary problems: aProblemList [

	library := aDictionary.
	problems := aProblemList.
	imports := #(  )
]

{ #category : 'building readers' }
KSDescriptionBuilder >> structReaderFrom: aSection type: aTypeName [

	| frame process reader |
	frame := self frameFrom: aSection terminator: nil.
	process := self processFrom: aSection.
	(process isNotNil and: [ frame isNil ]) ifTrue: [
		aSection fail: '`process` needs one of the keys `size`, `size-eos` and `terminator`' ].
	reader := KSStructReader new
		          setTypeName: aTypeName frame: frame process: process;
		          yourself.
	aSection at: 'parent' do: [ :parent |
			parent node value == false
				ifTrue: [ reader beWithoutParent ]
				ifFalse: [ reader parentExpression: parent expression ] ].
	^ reader
]

{ #category : 'building readers' }
KSDescriptionBuilder >> switchReaderFrom: aSection type: aTypeSection for: aTypeSpec [

	| cases default |
	self checkSwitch: aTypeSection.
	cases := Array streamContents: [ :out |
			         (aTypeSection at: 'cases') entriesDo: [ :key :each |
					         | reader |
					         reader := self readerFrom: aSection type: each for: aTypeSpec.
					         key text = '_'
						         ifTrue: [ default := reader ]
						         ifFalse: [ out nextPut: (KSSwitchCase expression: (each keyExpression: key) reader: reader) ] ] ].
	(default isNil and: [ (self frameFrom: aSection terminator: nil) isNotNil ]) ifTrue: [ default := self bytesReaderFrom: aSection ].
	^ KSSwitchReader new
		  setExpression: (aTypeSection at: 'switch-on') expression cases: cases default: default;
		  yourself
]

{ #category : 'building readers' }
KSDescriptionBuilder >> textReaderFrom: aSection type: aTypeName for: aTypeSpec [

	| encoding frame |
	encoding := (aSection at: 'encoding' do: [ :each | self encodingFrom: each ]) ifNil: [ aTypeSpec encoding ].
	encoding ifNil: [ aSection fail: 'a text needs an encoding: expected the key `encoding`, here or in `meta`' ].
	frame := self frameFrom: aSection terminator: (aTypeName simpleName = 'strz' ifTrue: [
				          ByteArray new: ((KSEncoding includes: encoding)
						           ifTrue: [ (KSEncoding named: encoding) unitSize ]
						           ifFalse: [ 1 ]) ]).
	frame ifNil: [ aSection fail: 'expected one of the keys `size`, `size-eos` and `terminator`' ].
	^ KSTextReader new
		  frame: frame process: nil;
		  encoding: encoding;
		  yourself
]
