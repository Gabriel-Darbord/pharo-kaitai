"
I write Pharo source for the expressions and the readers of a description. I visit them, and answer a text for each.

itemName is the variable that holds `_`, the value a rule or a repetition looks at. streamName is the variable that holds the stream to read from.

```smalltalk
(KSSourceWriter for: aGeneratedType) write: field reader
```
"
Class {
	#name : 'KSSourceWriter',
	#superclass : 'Object',
	#instVars : [
		'type',
		'itemName',
		'streamName',
		'structVariable'
	],
	#category : 'Kaitai-Generator',
	#package : 'Kaitai-Generator'
}

{ #category : 'instance creation' }
KSSourceWriter class >> for: aGeneratedType [

	^ self new setType: aGeneratedType
]

{ #category : 'private' }
KSSourceWriter >> isPlain: anExpression [
	"Answer whether an expression can be a literal array, which is made only once."

	^ anExpression isConstant and: [
		  anExpression type isEnumType not and: [
			  anExpression type elementType isNil or: [ anExpression type elementType isEnumType not ] ] ]
]

{ #category : 'accessing' }
KSSourceWriter >> itemName [

	^ itemName
]

{ #category : 'accessing' }
KSSourceWriter >> itemName: aString [

	itemName := aString
]

{ #category : 'initialization' }
KSSourceWriter >> setType: aGeneratedType [

	type := aGeneratedType.
	itemName := 'ksItem'.
	streamName := 'ksStream'
]

{ #category : 'accessing' }
KSSourceWriter >> streamName [

	^ streamName
]

{ #category : 'accessing' }
KSSourceWriter >> streamName: aString [

	streamName := aString
]

{ #category : 'accessing' }
KSSourceWriter >> structVariable [

	^ structVariable
]

{ #category : 'accessing' }
KSSourceWriter >> structVariable: aString [
	"Name the variable that takes a structure before its fields are read, so that they can find each other through it. It is nil when there is none."

	structVariable := aString
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitArrayLiteral: aLiteral [

	| sources |
	(self isPlain: aLiteral) ifTrue: [ ^ self writeValue: (aLiteral evaluateIn: nil) ].
	sources := aLiteral elements collect: [ :each | self write: each ].
	^ aLiteral isBytes
		  ifTrue: [ self writeCall: #bytesFrom: arguments: { (self writeBraces: sources) } ]
		  ifFalse: [ self writeBraces: sources ]
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitBinary: anExpression [

	| sources |
	sources := {
		           (self write: anExpression left).
		           (self write: anExpression right) }.
	anExpression isOperator ifTrue: [ ^ self writeCall: anExpression selector arguments: sources ].
	^ self write: anExpression selector between: sources
]

{ #category : 'visiting readers' }
KSSourceWriter >> visitBitsReader: aReader [

	^ (aReader isInteger
		   ifTrue: [ '({1} {2} {3})' ]
		   ifFalse: [ '(({1} {2} {3}) = 1)' ]) format: {
			  streamName.
			  (aReader isBigEndian
				   ifTrue: [ #readBitsBe: ]
				   ifFalse: [ #readBitsLe: ]).
			  aReader width }
]

{ #category : 'visiting readers' }
KSSourceWriter >> visitBytesReader: aReader [

	| source |
	source := self writeFrame: aReader frame prefix: 'readBytes'.
	^ aReader process ifNil: [ source ] ifNotNil: [ :process | self writeProcess: process of: source ]
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitCast: aCast [

	| source |
	source := self write: aCast receiver.
	^ aCast checkSelector ifNil: [ source ] ifNotNil: [ :selector | self writeCall: selector arguments: { source } ]
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitComparison: anExpression [

	| sources |
	sources := {
		           (self write: anExpression left).
		           (self write: anExpression right) }.
	anExpression isByOrder ifFalse: [ ^ self write: anExpression selector between: sources ].
	^ self write: anExpression selector between: {
			  (self writeCall: #compare:with: arguments: sources).
			  '0' }
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitEnumLiteral: aLiteral [

	^ '({1} named: {2})' format: {
			  (self writeEnum: aLiteral type enumSpec).
			  aLiteral memberName printString }
]

{ #category : 'visiting readers' }
KSSourceWriter >> visitEnumReader: aReader [
	"A `switch-on` that has no type for a value answers nil."

	^ (aReader reader canMiss
		   ifTrue: [ '({1} ifNotNil: [ :ksNumber | {2} at: ksNumber ])' ]
		   ifFalse: [ '({2} at: {1})' ]) format: {
			  (self write: aReader reader).
			  (self writeEnum: aReader enumSpec) }
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitIndexing: anIndexing [

	^ self writeCall: #elementOf:at: arguments: {
			  (self write: anIndexing receiver).
			  (self write: anIndexing index) }
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitInterpolation: anInterpolation [

	^ self writeCall: #join: arguments: { (self writeBraces: (anInterpolation parts collect: [ :each | self write: each ])) }
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitLiteral: aLiteral [

	^ self writeValue: aLiteral value
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitLogical: anExpression [

	^ '({1} {2}: [ {3} ])' format: {
			  (self write: anExpression left).
			  anExpression operator.
			  (self write: anExpression right) }
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitName: aName [

	| access |
	aName name = '_' ifTrue: [ ^ itemName ].
	aName name = '_index' ifTrue: [ ^ 'ksIndex' ].
	aName name = '_parent' ifTrue: [ ^ '(self ksParent)' ].
	access := aName access.
	access isLiteral ifTrue: [ ^ self write: access ].
	access isField ifFalse: [ ^ access selector asString ].
	access isInstance ifFalse: [ ^ type selectorFor: access ].
	^ '(self {1})' format: { (type selectorFor: access) }
]

{ #category : 'visiting readers' }
KSSourceWriter >> visitNumberReader: aReader [

	(aReader isBigEndian isNil and: [ aReader selectorBe ~= aReader selectorLe ]) ifTrue: [
			^ '(self ksIsLittleEndian ifTrue: [ {1} {2} ] ifFalse: [ {1} {3} ])' format: {
					  streamName.
					  aReader selectorLe.
					  aReader selectorBe } ].
	^ '({1} {2})' format: {
			  streamName.
			  (aReader isBigEndian = false
				   ifTrue: [ aReader selectorLe ]
				   ifFalse: [ aReader selectorBe ]) }
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitSend: aSend [

	| access receiver |
	access := aSend access.
	access isLiteral ifTrue: [ ^ self write: access ].
	receiver := self write: aSend receiver.
	access isField ifTrue: [
			^ '({1} {2})' format: {
					  receiver.
					  ((type generator typeFor: access owner) selectorFor: access) } ].
	access isNamed ifTrue: [
			^ self writeCall: #valueOf:in: arguments: {
					  access name printString.
					  receiver } ].
	access isOperator ifFalse: [
			^ '({1} {2})' format: {
					  receiver.
					  access selector } ].
	^ self writeCall: access selector arguments: { receiver } , (aSend arguments collect: [ :each | self write: each ])
]

{ #category : 'visiting readers' }
KSSourceWriter >> visitStructReader: aReader [

	| new stream |
	new := aReader spec
		       ifNil: [ '(KSStruct named: {1}) new' format: { aReader typeName printString printString } ]
		       ifNotNil: [ :spec | '{1} new' format: { (type generator typeFor: spec) className } ].
	aReader typeName arguments ifNotEmpty: [ :arguments |
			new := '({1} ksArguments: {2}; yourself)' format: {
					       new.
					       (self writeBraces: (arguments collect: [ :each | self write: each ])) } ].
	stream := self writeStreamOf: aReader.
	structVariable ifNotNil: [
			new := '({1} := {2})' format: {
					       structVariable.
					       new } ].
	aReader startsTree ifTrue: [
			^ '(self ksFrom: {1} read: {2})' format: {
					  stream.
					  new } ].
	^ '(self ksFrom: {1} parent: {2} root: {3} read: {4})' format: {
			  stream.
			  (self writeParentOf: aReader).
			  (aReader isExternal
				   ifTrue: [ 'nil' ]
				   ifFalse: [ 'ksRoot' ]).
			  new }
]

{ #category : 'visiting readers' }
KSSourceWriter >> visitSwitchReader: aReader [
	"The cases are in a method of their own."

	^ '(self {1} {2})' format: {
			  (type selectorForSwitch: aReader).
			  streamName }
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitTernary: anExpression [

	^ '({1} ifTrue: [ {2} ] ifFalse: [ {3} ])' format: {
			  (self write: anExpression condition).
			  (self write: anExpression whenTrue).
			  (self write: anExpression whenFalse) }
]

{ #category : 'visiting readers' }
KSSourceWriter >> visitTextReader: aReader [

	^ '(KSEncoding decode: {1} with: {2})' format: {
			  (self visitBytesReader: aReader).
			  aReader encoding printString }
]

{ #category : 'visiting expressions' }
KSSourceWriter >> visitUnary: anExpression [

	^ '({1} {2})' format: {
			  (self write: anExpression operand).
			  anExpression selector }
]

{ #category : 'writing' }
KSSourceWriter >> write: aNode [
	"Answer the source of an expression or of a reader, between parentheses where it could be needed. The formatter takes away those that are not."

	^ aNode acceptGenerator: self
]

{ #category : 'writing' }
KSSourceWriter >> write: aSelector between: sources [

	^ '({1} {2} {3})' format: {
			  sources first.
			  aSelector.
			  sources last }
]

{ #category : 'writing' }
KSSourceWriter >> writeArray: anArray [
	"Answer a literal array when all elements can be literals, because it is made only once."

	| sources |
	sources := anArray collect: [ :each |
			           each isNumber
				           ifTrue: [ each printString ]
				           ifFalse: [ self writeValue: each ] ].
	(sources anySatisfy: [ :each | '({' includes: each first ]) ifTrue: [ ^ self writeBraces: sources ].
	^ '#({1})' format: { (' ' join: sources) }
]

{ #category : 'writing' }
KSSourceWriter >> writeBraces: sources [

	^ '\{ {1} \}' format: { ('. ' join: sources) }
]

{ #category : 'writing' }
KSSourceWriter >> writeCall: aSelector arguments: sources [
	"Answer the source of a message to KSOperators."

	^ String streamContents: [ :out |
			  out << '(KSOperators'.
			  aSelector keywords with: sources do: [ :keyword :source |
					  out
						  space;
						  << keyword;
						  space;
						  << source ].
			  out << ')' ]
]

{ #category : 'writing' }
KSSourceWriter >> writeEnum: anEnumSpec [
	"Answer the source that gets a KSEnum."

	| owner |
	owner := type generator typeFor: anEnumSpec owner.
	^ '({1} {2})' format: {
			  owner className.
			  (owner selectorForEnum: anEnumSpec) }
]

{ #category : 'writing' }
KSSourceWriter >> writeFrame: aFrame prefix: aString [
	"Answer the source that reads the bytes of a frame, or that answers a stream on them: aString is `readBytes` or `substream`."

	| size |
	aFrame hasSize ifFalse: [
			^ '({1} {2}UpTo: {3} include: {4} consume: {5} eosError: {6})' format: {
					  streamName.
					  aString.
					  (self writeValue: aFrame terminator).
					  aFrame includesTerminator.
					  aFrame consumesTerminator.
					  aFrame needsTerminator } ].
	size := aFrame takesRest
		        ifTrue: [ '({1} align; remaining)' format: { streamName } ]
		        ifFalse: [ self writePresent: aFrame size ].
	aFrame keepsAll ifTrue: [
			^ '({1} {2}: {3})' format: {
					  streamName.
					  aString.
					  size } ].
	^ '({1} {2}: {3} strip: {4} upTo: {5} include: {6})' format: {
			  streamName.
			  aString.
			  size.
			  aFrame strippedByte printString.
			  (aFrame terminator ifNil: [ 'nil' ] ifNotNil: [ :bytes | self writeValue: bytes ]).
			  aFrame includesTerminator }
]

{ #category : 'writing' }
KSSourceWriter >> writeLayout: value [
	"Only checked syntax trees, generated class names and quoted literals enter the method."

	value isDictionary ifTrue: [ ^ self writeMap: value ].
	value isArray ifTrue: [ ^ type layoutArray: (value collect: [ :each | self writeLayout: each ]) ].
	(value isKindOf: KSExpression) ifTrue: [ ^ '[:ksItem | {1}]' format: { (self write: value) } ].
	(value isKindOf: KSRule) ifTrue: [ ^ '[:ksItem | {1}]' format: { (self writeRule: value) } ].
	(value isKindOf: KSTypeSpec) ifTrue: [ ^ (type generator typeFor: value) className ].
	(value isKindOf: KSEnumSpec) ifTrue: [ ^ self writeEnum: value ].
	value isSymbol ifTrue: [ ^ value printString ].
	^ self writeValue: value
]

{ #category : 'writing' }
KSSourceWriter >> writeMap: map [

	^ String streamContents: [ :out |
			  out << '(KSWriteContract newMap '.
			  map keys sorted do: [ :key | out << 'at: ' << key printString << ' put: ' << (self writeLayout: (map at: key)) << '; ' ].
			  out << 'yourself)' ]
]

{ #category : 'private' }
KSSourceWriter >> writeParentOf: aReader [

	(aReader isExternal or: [ aReader hasNoParent ]) ifTrue: [ ^ 'nil' ].
	^ aReader parentExpression ifNil: [ 'self' ] ifNotNil: [ :expression | self write: expression ]
]

{ #category : 'writing' }
KSSourceWriter >> writePresent: anExpression [
	"Answer the source of an expression that must have a value."

	anExpression isConstant ifTrue: [ ^ self write: anExpression ].
	^ '(KSOperators present: {1})' format: { (self write: anExpression) }
]

{ #category : 'writing' }
KSSourceWriter >> writeProcess: aProcessCall of: aSource [

	| arguments |
	aProcessCall name = 'zlib' ifTrue: [ ^ '(KSProcess zlib: {1} session: ksStream session)' format: { aSource } ].
	arguments := aProcessCall arguments collect: [ :each | self writePresent: each ].
	aProcessCall isBuiltIn ifTrue: [
			^ '(KSProcess {1}: {2} {3}: {4})' format: {
					  aProcessCall name.
					  aSource.
					  (aProcessCall name = 'xor'
						   ifTrue: [ 'with' ]
						   ifFalse: [ 'by' ]).
					  arguments first } ].
	^ '(KSProcess process: {1} with: {2} arguments: {3})' format: {
			  aSource.
			  aProcessCall name printString.
			  (self writeBraces: arguments) }
]

{ #category : 'writing' }
KSSourceWriter >> writeRule: aRule [
	"Answer the statement that checks the variable itemName."

	| sources |
	sources := aRule expressions collect: [ :each | self write: each ] as: Array.
	aRule selector == #validate:anyOf: ifTrue: [ sources := { (self writeBraces: sources) } ].
	aRule selector == #validate:when:expression: ifTrue: [
		sources := sources copyWith: (self writeString: aRule expressions first source) ].
	^ self writeCall: aRule selector arguments: { itemName } , sources
]

{ #category : 'private' }
KSSourceWriter >> writeStreamOf: aReader [
	"Answer the source of the stream a structure is read from."

	aReader frame ifNil: [ ^ streamName ].
	aReader process ifNil: [ ^ self writeFrame: aReader frame prefix: 'substream' ].
	^ '({1} streamOnUnpacked: {2})' format: {
			  streamName.
			  (self writeProcess: aReader process of: (self writeFrame: aReader frame prefix: 'readBytes')) }
]

{ #category : 'writing' }
KSSourceWriter >> writeString: aString [
	"A line end inside a literal would change when the source is stored in a file."

	(aString anySatisfy: [ :each | each asInteger < 32 ]) ifFalse: [ ^ aString printString ].
	^ '(String withAll: (#({1}) collect: [ :each | each asCharacter ]))' format:
		  { (' ' join: (aString collect: [ :each | each asInteger printString ] as: Array)) }
]

{ #category : 'writing' }
KSSourceWriter >> writeValue: anObject [
	"Answer the source of a value that is known when the class is made."

	anObject isArray ifTrue: [ ^ self writeArray: anObject ].
	anObject isString ifTrue: [ ^ self writeString: anObject ].
	anObject isCollection ifTrue: [ ^ '#[{1}]' format: { (' ' join: (anObject collect: [ :each | each printString ] as: Array)) } ].
	^ '({1})' format: { anObject printString }
]
