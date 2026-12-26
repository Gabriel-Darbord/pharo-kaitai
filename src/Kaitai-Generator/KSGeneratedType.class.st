"
I am one class to be made by a KSClassGenerator. I give every field a selector, and write the source of the methods.
"
Class {
	#name : 'KSGeneratedType',
	#superclass : 'Object',
	#instVars : [
		'spec',
		'className',
		'selectors',
		'methods',
		'classMethods',
		'generator',
		'writer',
		'switchSelectors'
	],
	#category : 'Kaitai-Generator',
	#package : 'Kaitai-Generator'
}

{ #category : 'instance creation' }
KSGeneratedType class >> spec: aTypeSpec className: aString generator: aGenerator [

	^ self new setSpec: aTypeSpec className: aString generator: aGenerator
]

{ #category : 'writing' }
KSGeneratedType >> add: aBlock in: aProtocol [
	"Add an instance method, whose source aBlock writes on a stream."

	methods add: aProtocol -> (self formatted: (String streamContents: aBlock))
]

{ #category : 'writing' }
KSGeneratedType >> addSwitch: aReader named: aSelector [
	"Write the method that reads a `switch-on`. Members of an enumeration are compared by their integers."

	| stream isEnum key |
	stream := writer streamName.
	writer streamName: 'aStream'.
	isEnum := aReader expression type isEnumType.
	key := writer write: aReader expression.
	isEnum ifTrue: [ key := writer writeCall: #keyOf: arguments: { key } ].
	self
		add: [ :out |
				out << ('{1} aStream | ksKey | ksKey := {2}. ' format: {
						 aSelector.
						 key }).
				aReader cases do: [ :each |
						out << ('ksKey = {1} ifTrue: [ ^ {2} ]. ' format: {
								 (self keyOf: each expression isEnum: isEnum).
								 (writer write: each reader) }) ].
				out << '^ ' << (aReader default ifNil: [ 'nil' ] ifNotNil: [ :default | writer write: default ]) ]
		in: 'reading'.
	writer streamName: stream
]

{ #category : 'writing' }
KSGeneratedType >> addToClass: aBlock in: aProtocol [

	classMethods add: aProtocol -> (self formatted: (String streamContents: aBlock))
]

{ #category : 'selectors' }
KSGeneratedType >> camelCase: aName [
	"Answer `lenData` for `len_data`."

	| parts |
	parts := aName substrings: '_'.
	^ String streamContents: [ :out |
			  out << parts first.
			  parts allButFirstDo: [ :each | out << each capitalized ] ]
]

{ #category : 'accessing' }
KSGeneratedType >> classMethods [

	^ classMethods
]

{ #category : 'accessing' }
KSGeneratedType >> className [

	^ className
]

{ #category : 'writing' }
KSGeneratedType >> comment [

	^ String streamContents: [ :out |
			  out << 'I read the type `' << ('::' join: spec names) << '`'.
			  spec fileName ifNotNil: [ :name | out << ' of `' << name << '`' ].
			  out << '. I was made by KSClassGenerator: do not edit me, generate me again.'.
			  spec doc ifNotNil: [ :doc |
					  out
						  cr;
						  cr;
						  << doc trim withInternalLineEndings ].
			  (spec isTopLevel and: [ spec parameters isEmpty ]) ifTrue: [
					  out
						  cr;
						  cr;
						  << ('	{1} fromFile: aFileReference' format: { className }) ] ]
]

{ #category : 'private' }
KSGeneratedType >> elementOf: aField into: aVariable [
	"Answer the statements that read one element and add it. Those of a `repeat: until` end with its condition."

	| value last |
	value := writer write: aField reader.
	last := aField repetition lastCondition.
	(aField rules isEmpty and: [ last isNil ]) ifTrue: [
			^ (aField reader canMiss
				   ifTrue: [ '{1} ifNotNil: [ :ksItem | {2} add: ksItem ]' ]
				   ifFalse: [ '{2} add: {1}' ]) format: {
					  value.
					  aVariable } ].
	^ String streamContents: [ :out |
			  out << '| ksItem | ksItem := ' << value << '. '.
			  aField reader canMiss ifTrue: [ out << 'ksItem ifNotNil: [ ' ].
			  out << aVariable << ' add: ksItem'.
			  aField reader canMiss ifTrue: [ out << ' ]' ].
			  out << '. '.
			  aField rules do: [ :each | out << (writer writeRule: each) << '. ' ].
			  last ifNotNil: [ out << (writer write: last) ] ]
]

{ #category : 'private' }
KSGeneratedType >> formatted: aSource [

	^ (OCParser parseMethod: aSource) formattedCode
]

{ #category : 'selectors' }
KSGeneratedType >> freeNameFor: aString [
	"The variables and messages of my own code start with `ks`, so no field may have such a name. A word behind it would not help: `ksOwnerField` is one of them."

	(self isOwnName: aString) ifTrue: [ ^ 'field' , aString capitalized ].
	^ (self isReserved: aString)
		  ifTrue: [ aString , 'Field' ]
		  ifFalse: [ aString ]
]

{ #category : 'accessing' }
KSGeneratedType >> generator [

	^ generator
]

{ #category : 'selectors' }
KSGeneratedType >> isOwnName: aString [
	"Answer whether a name looks like those of KSStruct and of the methods I write, such as `ksStream`."

	^ aString size > 2 and: [ (aString beginsWith: 'ks') and: [ (aString at: 3) isUppercase ] ]
]

{ #category : 'selectors' }
KSGeneratedType >> isReserved: aString [
	"Answer whether a name means something for every object of Pharo already, or for every structure. Methods that some other package adds to Object do not count, so that the names do not depend on the image."

	| method |
	(#( 'self' 'super' 'nil' 'true' 'false' 'thisContext' 'thisProcess' 'aStream' 'anArray' ) includes: aString) ifTrue: [ ^ true ].
	method := KSGeneratedStruct lookupSelector: aString asSymbol.
	^ method isNotNil and: [ #( 'Kernel' 'Kaitai' ) anySatisfy: [ :each | method package name beginsWith: each ] ]
]

{ #category : 'private' }
KSGeneratedType >> keyOf: anExpression isEnum: aBoolean [

	aBoolean ifFalse: [ ^ writer write: anExpression ].
	^ anExpression isConstant
		  ifTrue: [ (KSOperators keyOf: (anExpression evaluateIn: nil)) printString ]
		  ifFalse: [ writer writeCall: #keyOf: arguments: { (writer write: anExpression) } ]
]

{ #category : 'writing' }
KSGeneratedType >> layoutArray: sources [
	"Split long sequences and switch tables before a dynamic array exhausts the method frame."

	| parts |
	sources size <= 8 ifTrue: [ ^ writer writeBraces: sources ].
	parts := OrderedCollection new.
	1 to: sources size by: 8 do: [ :i |
			| selector |
			selector := 'ksLayoutPart' , methods size printString.
			self
				add: [ :out | out << selector << ' ^ ' << (writer writeBraces: (sources copyFrom: i to: (i + 7 min: sources size))) ]
				in: 'writing'.
			parts add: 'self ' , selector ].
	^ '(KSWriteContract concatenate: {1})' format: { (self layoutArray: parts) }
]

{ #category : 'accessing' }
KSGeneratedType >> methods [

	^ methods
]

{ #category : 'accessing' }
KSGeneratedType >> namedFields [

	^ spec fields select: [ :each | each name isNotNil ]
]

{ #category : 'selectors' }
KSGeneratedType >> newSelectorFor: aName [

	| base selector count |
	base := self freeNameFor: (self camelCase: aName).
	selector := base.
	count := 1.
	[ selectors includes: selector ] whileTrue: [
			count := count + 1.
			selector := base , count printString ].
	^ selector
]

{ #category : 'selectors' }
KSGeneratedType >> readerSelectorFor: aField at: anInteger [
	"An underscore cannot come from the name of a field, so it keeps my own names apart: #ksReadFields reads all of them."

	| selector |
	aField name ifNil: [ ^ 'ksReadUnnamed_' , anInteger printString ].
	selector := 'ksRead' , (selectors at: aField) capitalized.
	^ selector = #ksReadFields
		  ifTrue: [ 'ksReadFields_' ]
		  ifFalse: [ selector ]
]

{ #category : 'selectors' }
KSGeneratedType >> selectorFor: aField [
	"Answer the selector of the accessor, which is the name of the slot too."

	^ selectors at: aField
]

{ #category : 'selectors' }
KSGeneratedType >> selectorForEnum: anEnumSpec [
	"Answer the class method that answers an enumeration of mine."

	^ (self camelCase: (anEnumSpec name splitOn: '::') last) , 'Enum'
]

{ #category : 'selectors' }
KSGeneratedType >> selectorForSwitch: aReader [
	"Answer the method that reads a `switch-on`, and write it when it is needed for the first time."

	^ switchSelectors at: aReader ifAbsent: [
			  | selector |
			  selector := switchSelectors
				              at: aReader
				              put:
				              (String streamContents: [ :stream | stream << 'ksSwitch' << (switchSelectors size + 1) printString << ':' ]).
			  self addSwitch: aReader named: selector.
			  selector ]
]

{ #category : 'initialization' }
KSGeneratedType >> setSpec: aTypeSpec className: aString generator: aGenerator [

	spec := aTypeSpec.
	className := aString.
	generator := aGenerator.
	selectors := IdentityDictionary new.
	switchSelectors := IdentityDictionary new.
	writer := KSSourceWriter for: self.
	self namedFields do: [ :each | selectors at: each put: (self newSelectorFor: each name) ]
]

{ #category : 'accessing' }
KSGeneratedType >> slotNames [

	^ self namedFields collect: [ :each | selectors at: each ]
]

{ #category : 'private' }
KSGeneratedType >> sourceOfComputed: aField [

	| source |
	source := writer write: aField expression.
	aField enumSpec ifNotNil: [ :enum |
			source := '({1} ifNotNil: [ :ksNumber | {2} at: ksNumber ])' format: {
					          source.
					          (writer writeEnum: enum) } ].
	^ aField condition ifNil: [ source ] ifNotNil: [ :condition |
			  '{1} ifTrue: [ {2} ]' format: {
					  (writer write: condition).
					  source } ]
]

{ #category : 'accessing' }
KSGeneratedType >> spec [

	^ spec
]

{ #category : 'visiting' }
KSGeneratedType >> visitRepeatCount: aField [

	^ 'self ksRepeat: {1} on: {2} do: [ ' format: {
			  (writer write: aField repetition expression).
			  writer streamName }
]

{ #category : 'visiting' }
KSGeneratedType >> visitRepeatToEnd: aField [

	^ 'self ksRepeatOn: {1} do: [ ' format: { writer streamName }
]

{ #category : 'visiting' }
KSGeneratedType >> visitRepeatUntil: aField [

	^ 'self ksRepeatOn: {1} until: [ ' format: { writer streamName }
]

{ #category : 'writing' }
KSGeneratedType >> writeAccessor: aField [

	aField name ifNil: [ ^ self ].
	self
		add: [ :out |
				out << (selectors at: aField).
				self writeDocOf: aField on: out.
				out << ' ^ ' << (selectors at: aField) ]
		in: 'accessing'
]

{ #category : 'writing' }
KSGeneratedType >> writeClassSide [

	self addToClass: [ :out | out << ('ksyId ^ {1}' format: { spec name printString }) ] in: 'accessing'.
	self
		addToClass: [ :out |
				out << 'ksFields ^ #('.
				self namedFields do: [ :each |
						out << (' {1} #{2}' format: {
								 each name printString.
								 (selectors at: each) }) ].
				out << ')' ]
		in: 'accessing'.
	self
		addToClass: [ :out |
				out << 'ksInstanceNames ^ #('.
				self namedFields do: [ :each | each isInstance ifTrue: [ out << ' ' << each name printString ] ].
				out << ')' ]
		in: 'accessing'.
	spec enums do: [ :each | self writeEnum: each ]
]

{ #category : 'writing' }
KSGeneratedType >> writeDocOf: aField on: aStream [

	aField doc ifNil: [ ^ self ].
	aStream
		cr;
		<< $";
		<< (aField doc trim withInternalLineEndings copyReplaceAll: '"' with: '""');
		<< $";
		cr;
		cr
]

{ #category : 'writing' }
KSGeneratedType >> writeEndianSwitch: anEndianSwitch [

	self
		add: [ :out |
				out << 'ksIsLowByteFirst "Answer nil when no case matches." | ksKey | ksKey := ' << (writer write: anEndianSwitch expression)
				<< '. '.
				anEndianSwitch cases do: [ :each |
						each key ifNotNil: [ :key | out << ('ksKey = {1} ifTrue: [' format: { (writer write: key) }) ].
						out << '^ '.
						out print: each value == #le.
						each key ifNotNil: [ out << ']. ' ] ].
				(anEndianSwitch cases anySatisfy: [ :each | each key isNil ]) ifFalse: [ out << '^ nil' ] ]
		in: 'reading'
]

{ #category : 'writing' }
KSGeneratedType >> writeEnum: anEnumSpec [

	self
		addToClass: [ :out |
				out << (self selectorForEnum: anEnumSpec) << ' ^ self ksEnum: ' << anEnumSpec name printString << ' members: #('.
				anEnumSpec enum members do: [ :each |
						out << (' {1} {2}' format: {
								 each value.
								 each name printString }) ].
				out << ')' ]
		in: 'enumerations'
]

{ #category : 'writing' }
KSGeneratedType >> writeInstance: aField [

	aField isComputed
		ifTrue: [ self writeInstance: aField from: (self sourceOfComputed: aField) ]
		ifFalse: [
				| selector |
				selector := self readerSelectorFor: aField at: 0.
				self writeInstance: aField from: 'self ' , selector.
				self writePlaced: aField named: selector ]
]

{ #category : 'writing' }
KSGeneratedType >> writeInstance: aField from: aSource [

	self
		add: [ :out |
				out << (selectors at: aField).
				self writeDocOf: aField on: out.
				out << (' ^ {1} ifNil: [ {1} := self ksInstance: {2} do: [ {3} ] ]' format: {
						 (selectors at: aField).
						 aField name printString.
						 aSource }) ]
		in: 'accessing - computed'
]

{ #category : 'writing' }
KSGeneratedType >> writeLayout [

	| selectorsForFields |
	selectorsForFields := OrderedCollection new.
	(KSWriteLayout new fieldsOf: spec) withIndexDo: [ :field :index |
			| selector |
			selector := 'ksLayout' , index printString.
			selectorsForFields add: 'self ' , selector.
			self add: [ :out | out << selector << ' ^ ' << (writer writeLayout: field) ] in: 'writing' ].
	self add: [ :out | out << 'ksLayout ^ ' << (self layoutArray: selectorsForFields) ] in: 'writing'.
	spec endianSwitch ifNotNil: [ self add: [ :out | out << 'ksChooseEndian ksLittleEndian := self ksIsLowByteFirst' ] in: 'writing' ]
]

{ #category : 'writing' }
KSGeneratedType >> writeMethods [
	"Fill methods and classMethods with an association for each method: its protocol, and its source."

	methods := OrderedCollection new.
	classMethods := OrderedCollection new.
	self
		writeClassSide;
		writeLayout;
		writeParameters;
		writeReadFields;
		writeTitle.
	spec fields do: [ :each |
			each isInstance
				ifTrue: [ self writeInstance: each ]
				ifFalse: [ self writeAccessor: each ] ].
	spec seq withIndexDo: [ :each :index | self writeSeqField: each named: (self readerSelectorFor: each at: index) ]
]

{ #category : 'writing' }
KSGeneratedType >> writeParameters [

	spec parameters ifEmpty: [ ^ self ].
	self
		add: [ :out |
				out << 'ksArguments: anArray '.
				spec parameters withIndexDo: [ :each :index |
						out << ('{1} := anArray at: {2}. ' format: {
								 (selectors at: each).
								 index }) ] ]
		in: 'initialization'
]

{ #category : 'writing' }
KSGeneratedType >> writePlaced: aField named: aSelector [
	"Write the method that reads an instance with a place in the data."

	| variable |
	variable := selectors at: aField.
	self
		add: [ :out |
				out << aSelector << ' '.
				aField ioExpression ifNotNil: [ out << '| ksSource | ' ].
				aField condition ifNotNil: [ :condition | out << (writer write: condition) << ' ifFalse: [ ^ nil ]. ' ].
				aField ioExpression ifNotNil: [ :expression |
						out << 'ksSource := ' << (writer writePresent: expression) << '. '.
						writer streamName: 'ksSource' ].
				out << ('^ [ self ksInstance: {1} on: {2} at: {3} do: [ ' format: {
						 aField name printString.
						 writer streamName.
						 (aField position ifNil: [ 'nil' ] ifNotNil: [ :position | writer writePresent: position ]) }).
				self writeReadOf: aField into: variable on: out.
				out << variable << ' ] ] ifCurtailed: [ ' << variable << ' := nil ]'.
				writer streamName: 'ksStream' ]
		in: 'reading'
]

{ #category : 'writing' }
KSGeneratedType >> writeReadFields [

	self
		add: [ :out |
				out << 'ksReadFields '.
				spec endianSwitch ifNotNil: [ out << 'ksLittleEndian := self ksIsLowByteFirst. ' ].
				spec seq withIndexDo: [ :each :index | out << ('self {1}. ' format: { (self readerSelectorFor: each at: index) }) ] ]
		in: 'reading'.
	spec endianSwitch ifNotNil: [ :switch | self writeEndianSwitch: switch ]
]

{ #category : 'writing' }
KSGeneratedType >> writeReadOf: aField into: aVariable on: aStream [
	"Write the statements that read a field and store its value in a variable."

	aField repetition
		ifNil: [
				(aField reader isStructReader and: [ writer structVariable isNotNil ]) ifFalse: [ aStream << aVariable << ' := ' ].
				aStream << (writer write: aField reader) << '. '.
				writer itemName: aVariable.
				aField rules do: [ :each | aStream << (writer writeRule: each) << '. ' ].
				writer itemName: 'ksItem' ]
		ifNotNil: [ :repetition |
				aStream << aVariable << ' := OrderedCollection new. ' << (repetition acceptGenerator: self field: aField)
				<< (self elementOf: aField into: aVariable) << ' ]. ' << aVariable << ' := ' << aVariable << ' asArray. ' ]
]

{ #category : 'writing' }
KSGeneratedType >> writeSeqField: aField named: aSelector [

	| variable |
	variable := aField name ifNil: [ 'ksValue' ] ifNotNil: [ selectors at: aField ].
	(aField name isNotNil and: [ aField repetition isNil ]) ifTrue: [ writer structVariable: variable ].
	self
		add: [ :out |
				out << aSelector << ' '.
				aField name ifNil: [ out << '| ksValue | ' ].
				out << 'ksField := ' << aField name printString << '. '.
				aField condition ifNotNil: [ :condition | out << (writer write: condition) << ' ifFalse: [ ^ self ]. ' ].
				self writeReadOf: aField into: variable on: out ]
		in: 'reading'.
	writer structVariable: nil
]

{ #category : 'writing' }
KSGeneratedType >> writeTitle [

	spec titleExpression ifNil: [ ^ self ].
	self
		add: [ :out | out << ('ksTitle ^ self ksTitleFrom: [ {1} ]' format: { (writer write: spec titleExpression) }) ]
		in: 'printing'
]
