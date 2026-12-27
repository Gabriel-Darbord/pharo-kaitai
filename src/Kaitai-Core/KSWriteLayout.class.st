"
I translate checked readers into field descriptions shared by the interpreter and the class generator. Expressions stay as syntax trees until the generator turns them into methods.

	KSWriteLayout new fieldsOf: description type
"
Class {
	#name : 'KSWriteLayout',
	#superclass : 'Object',
	#category : 'Kaitai-Core-Writing',
	#package : 'Kaitai-Core',
	#tag : 'Writing'
}

{ #category : 'visiting' }
KSWriteLayout >> field: field of: spec [

	| layout |
	layout := OrderedDictionary new.
	layout
		at: #name put: field name;
		at: #location put: spec rootSpec name , field path.
	(spec parameters includes: field) ifTrue: [
			layout at: #kind put: #parameter.
			^ layout ].
	field isComputed ifTrue: [
			layout at: #kind put: #computed.
			^ layout ].
	layout
		at: #kind put: (field isInstance
				 ifTrue: [ #instance ]
				 ifFalse: [ #sequence ]);
		at: #condition put: field condition;
		at: #reader put: (field reader acceptGenerator: self);
		at: #rules put: field rules.
	field rules do: [ :rule | (rule path endsWith: '/contents') ifTrue: [ layout at: #contents put: rule expressions first value ] ].
	field repetition ifNotNil: [ :repeat | layout at: #repeat put: (repeat acceptGenerator: self field: field) ].
	field isInstance ifTrue: [ self instance: field into: layout ].
	^ layout
]

{ #category : 'visiting' }
KSWriteLayout >> fieldsOf: aSpec [

	^ aSpec fields collect: [ :field | self field: field of: aSpec ] as: Array
]

{ #category : 'visiting' }
KSWriteLayout >> frameOf: reader into: result [

	reader frame ifNotNil: [ :frame |
			result
				at: #size put: frame size;
				at: #rest put: frame takesRest;
				at: #pad put: frame padByte;
				at: #term put: frame terminator;
				at: #include put: frame includesTerminator;
				at: #consume put: frame consumesTerminator;
				at: #required put: frame needsTerminator ].
	reader process ifNotNil: [ :process |
			result
				at: #process put: process name;
				at: #keys put: process arguments asArray ]
]

{ #category : 'visiting' }
KSWriteLayout >> hasConstantValidation: field [

	field condition ifNotNil: [ ^ false ].
	field repetition ifNotNil: [ ^ false ].
	^ field rules isNotEmpty and: [ field rules allSatisfy: [ :rule | rule expressions allSatisfy: #isConstant ] ]
]

{ #category : 'visiting' }
KSWriteLayout >> instance: field into: layout [

	(self hasConstantValidation: field) ifTrue: [ layout at: #constantValidation put: true ].
	layout
		at: #io put: field ioExpression;
		at: #position put: field position
]

{ #category : 'visiting' }
KSWriteLayout >> visitBitsReader: reader [

	^ Dictionary newFrom: {
			  (#kind -> #bits).
			  (#width -> reader width).
			  (#big -> reader isBigEndian).
			  (#boolean -> reader isInteger not) }
]

{ #category : 'visiting' }
KSWriteLayout >> visitBytesReader: reader [

	| result |
	result := Dictionary new.
	result at: #kind put: #bytes.
	self frameOf: reader into: result.
	^ result
]

{ #category : 'visiting' }
KSWriteLayout >> visitEnumReader: reader [

	^ Dictionary newFrom: {
			  (#kind -> #enum).
			  (#enum -> reader enumSpec).
			  (#base -> (reader reader acceptGenerator: self)) }
]

{ #category : 'visiting' }
KSWriteLayout >> visitNumberReader: reader [

	^ Dictionary newFrom: {
			  (#kind -> #number).
			  (#width -> reader sizeInBits).
			  (#big -> reader isBigEndian).
			  (#format -> (reader selectorBe at: 5)) }
]

{ #category : 'visiting' }
KSWriteLayout >> visitRepeatCount: field [

	^ {
		  #count.
		  field repetition expression }
]

{ #category : 'visiting' }
KSWriteLayout >> visitRepeatToEnd: field [

	^ #( end )
]

{ #category : 'visiting' }
KSWriteLayout >> visitRepeatUntil: field [

	^ {
		  #until.
		  field repetition expression }
]

{ #category : 'visiting' }
KSWriteLayout >> visitStructReader: reader [

	| result |
	result := Dictionary newFrom: {
			          (#kind -> #struct).
			          (#type -> reader spec).
			          (#arguments -> reader typeName arguments asArray).
			          (#external -> reader isExternal).
			          (#root -> reader startsTree).
			          (#noParent -> reader hasNoParent).
			          (#parent -> reader parentExpression) }.
	reader spec ifNil: [ result at: #opaque put: reader typeName printString ].
	self frameOf: reader into: result.
	^ result
]

{ #category : 'visiting' }
KSWriteLayout >> visitSwitchReader: reader [

	^ Dictionary newFrom: {
			  (#kind -> #switch).
			  (#on -> reader expression).
			  (#cases -> (reader cases
				    collect: [ :each |
						    {
							    each expression.
							    (each reader acceptGenerator: self) } ]
				    as: Array)).
			  (#default -> (reader default ifNotNil: [ :each | each acceptGenerator: self ])) }
]

{ #category : 'visiting' }
KSWriteLayout >> visitTextReader: reader [

	^ (self visitBytesReader: reader)
		  at: #encoding put: reader encoding;
		  yourself
]
