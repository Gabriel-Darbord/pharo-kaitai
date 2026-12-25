"
I make the syntax tree of an expression, or signal a KSExpressionError that says what was expected.

	KSExpressionParser parse: 'len + 1'
	KSExpressionParser parseTypeName: 'entry(5)'

A KSTokenizer splits the text first. Then every level of precedence has a method; from the weakest to the strongest: `? :`, `or`, `and`, `not`, comparisons, `|`, `^`, `&`, shifts, `+ -`, `* / %`, the signs `-` and `~`, and what follows a value: `.name`, `(...)`, `[...]`. Comparisons cannot be chained.
"
Class {
	#name : 'KSExpressionParser',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'index'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'parsing' }
KSExpressionParser class >> parse: aString [
	"Answer the syntax tree of an expression."

	^ (self new tokens: (KSTokenizer tokensOf: aString)) parseAll: [ :parser | parser parseTernary ]
]

{ #category : 'parsing' }
KSExpressionParser class >> parseProcess: aString [
	"Answer the KSTypeName that holds the name of a process and its arguments. Points separate the parts of the name."

	^ (self new tokens: (KSTokenizer tokensOf: aString)) parseAll: [ :parser | parser parseProcess ]
]

{ #category : 'parsing' }
KSExpressionParser class >> parseTypeName: aString [
	"Answer the KSTypeName of a type with its arguments, as it stands behind `type`."

	^ (self new tokens: (KSTokenizer tokensOf: aString)) parseAll: [ :parser | parser parseTypeCall ]
]

{ #category : 'scanning' }
KSExpressionParser >> accept: aString [
	"Go behind an operator or a word if it stands here, and answer whether it did."

	(self is: aString) ifFalse: [ ^ false ].
	index := index + 1.
	^ true
]

{ #category : 'scanning' }
KSExpressionParser >> acceptAny: anArray [
	"Go behind one of some operators, and answer it, or nil when none stands here."

	anArray do: [ :each | (self accept: each) ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'scanning' }
KSExpressionParser >> current [

	^ tokens at: index
]

{ #category : 'scanning' }
KSExpressionParser >> expect: aString [

	(self accept: aString) ifFalse: [ ^ self failExpecting: (String streamContents: [ :stream | stream << '`' << aString << '`' ]) ]
]

{ #category : 'errors' }
KSExpressionParser >> failExpecting: aString [

	^ KSExpressionError signal: (String streamContents: [ :out |
				   out << 'expected ' << aString << ' at position '.
				   out print: self current position.
				   out << ', found '.
				   out print: self current ])
]

{ #category : 'scanning' }
KSExpressionParser >> is: aString [

	^ self current is: aString
]

{ #category : 'parsing' }
KSExpressionParser >> literal: anObject [

	index := index + 1.
	^ KSLiteral value: anObject
]

{ #category : 'scanning' }
KSExpressionParser >> nextName [

	| token |
	token := self current.
	token kind = #name ifFalse: [ ^ self failExpecting: 'a name' ].
	index := index + 1.
	^ token value
]

{ #category : 'parsing' }
KSExpressionParser >> parseAll: aBlock [

	| result |
	result := aBlock value: self.
	self current kind = #end ifFalse: [ ^ self failExpecting: 'the end of the expression' ].
	^ result
]

{ #category : 'parsing' }
KSExpressionParser >> parseAnd [

	| left |
	left := self parseNot.
	[ self accept: 'and' ] whileTrue: [ left := KSLogical operator: 'and' left: left right: self parseNot ].
	^ left
]

{ #category : 'parsing' }
KSExpressionParser >> parseArguments [
	"Answer the expressions between parentheses, or nil when no parenthesis stands here."

	(self accept: '(') ifFalse: [ ^ nil ].
	^ self parseListUpTo: ')'
]

{ #category : 'parsing' }
KSExpressionParser >> parseArrayLiteral [
	"A comma after the last element is allowed, as in the library of formats."

	^ KSArrayLiteral elements: (Array streamContents: [ :out |
				   (self accept: ']') ifFalse: [
						   out nextPut: self parseTernary.
						   [ (self accept: ',') and: [ (self is: ']') not ] ] whileTrue: [ out nextPut: self parseTernary ].
						   self expect: ']' ] ])
]

{ #category : 'parsing' }
KSExpressionParser >> parseAtom [

	| token |
	token := self current.
	token kind = #number ifTrue: [ ^ self literal: token value ].
	token kind = #string ifTrue: [ ^ self parseString ].
	token kind = #interpolation ifTrue: [ ^ self parseInterpolation ].
	(self accept: '(') ifTrue: [
			| expression |
			expression := self parseTernary.
			self expect: ')'.
			^ expression ].
	(self accept: '[') ifTrue: [ ^ self parseArrayLiteral ].
	(self is: '::') ifTrue: [ ^ self parseEnumLiteral ].
	token kind = #name ifTrue: [ ^ self parseName ].
	^ self failExpecting: 'a value'
]

{ #category : 'parsing' }
KSExpressionParser >> parseBinary: aLevel [
	"Parse the operators on numbers. Those of a higher level bind more strongly."

	| levels left operator |
	levels := #( #( '|' ) #( '^' ) #( '&' ) #( '<<' '>>' ) #( '+' '-' ) #( '*' '/' '%' ) ).
	aLevel > levels size ifTrue: [ ^ self parseSign ].
	left := self parseBinary: aLevel + 1.
	[ (operator := self acceptAny: (levels at: aLevel)) isNil ] whileFalse: [
		left := KSBinary operator: operator left: left right: (self parseBinary: aLevel + 1) ].
	^ left
]

{ #category : 'parsing' }
KSExpressionParser >> parseComparison [

	| left operator |
	left := self parseBinary: 1.
	operator := self acceptAny: #( '==' '!=' '<=' '>=' '<' '>' ).
	operator ifNil: [ ^ left ].
	^ KSComparison operator: operator left: left right: (self parseBinary: 1)
]

{ #category : 'parsing' }
KSExpressionParser >> parseEnumLiteral [

	| isAbsolute names |
	isAbsolute := self accept: '::'.
	names := self parseNamesSeparatedBy: '::'.
	names size < 2 ifTrue: [ ^ self failExpecting: '`::` and the name of a member' ].
	^ KSEnumLiteral names: names isAbsolute: isAbsolute
]

{ #category : 'parsing' }
KSExpressionParser >> parseInterpolation [

	| parts |
	parts := self current value collect: [ :part |
			         part isString
				         ifTrue: [ KSLiteral value: part ]
				         ifFalse: [ (self class new tokens: part) parseAll: [ :parser | parser parseTernary ] ] ].
	index := index + 1.
	^ KSInterpolation parts: parts
]

{ #category : 'parsing' }
KSExpressionParser >> parseListUpTo: aString [

	(self accept: aString) ifTrue: [ ^ #(  ) ].
	^ Array streamContents: [ :out |
			  out nextPut: self parseTernary.
			  [ self accept: ',' ] whileTrue: [ out nextPut: self parseTernary ].
			  self expect: aString ]
]

{ #category : 'parsing' }
KSExpressionParser >> parseMemberOf: anExpression [

	| name |
	name := self nextName.
	(name = 'as' and: [ self is: '<' ]) ifTrue: [ ^ KSCast receiver: anExpression typeName: self parseTypeBetweenAngles ].
	^ KSSend receiver: anExpression name: name arguments: (self parseArguments ifNil: [ #(  ) ])
]

{ #category : 'parsing' }
KSExpressionParser >> parseName [

	(self accept: 'true') ifTrue: [ ^ KSLiteral value: true ].
	(self accept: 'false') ifTrue: [ ^ KSLiteral value: false ].
	(#( 'and' 'or' 'not' ) includes: self current value) ifTrue: [ ^ self failExpecting: 'a value' ].
	((tokens at: index + 1) is: '::') ifTrue: [ ^ self parseEnumLiteral ].
	((tokens at: index + 1) is: '<') ifTrue: [
		(#( 'sizeof' 'bitsizeof' ) includes: self current value) ifTrue: [ ^ self parseSizeOf ] ].
	^ KSName name: self nextName
]

{ #category : 'parsing' }
KSExpressionParser >> parseNamesSeparatedBy: aString [

	^ Array streamContents: [ :out |
			  out nextPut: self nextName.
			  [ self accept: aString ] whileTrue: [ out nextPut: self nextName ] ]
]

{ #category : 'parsing' }
KSExpressionParser >> parseNot [

	(self accept: 'not') ifTrue: [ ^ KSUnary operator: 'not' operand: self parseNot ].
	^ self parseComparison
]

{ #category : 'parsing' }
KSExpressionParser >> parseOr [

	| left |
	left := self parseAnd.
	[ self accept: 'or' ] whileTrue: [ left := KSLogical operator: 'or' left: left right: self parseAnd ].
	^ left
]

{ #category : 'parsing' }
KSExpressionParser >> parsePostfix [

	| expression |
	expression := self parseAtom.
	[
		(self accept: '.')
			ifTrue: [
					expression := self parseMemberOf: expression.
					true ]
			ifFalse: [
					(self accept: '[')
						ifTrue: [
								expression := KSIndexing receiver: expression index: self parseTernary.
								self expect: ']'.
								true ]
						ifFalse: [ false ] ] ] whileTrue.
	^ expression
]

{ #category : 'parsing' }
KSExpressionParser >> parseProcess [

	^ KSTypeName
		  names: (self parseNamesSeparatedBy: '.')
		  isAbsolute: false
		  isArray: false
		  arguments: (self parseArguments ifNil: [ #(  ) ])
]

{ #category : 'parsing' }
KSExpressionParser >> parseSign [
	"A plus sign changes nothing."

	| operator |
	operator := self acceptAny: #( '-' '~' '+' ).
	operator = '+' ifTrue: [ ^ self parseSign ].
	operator ifNotNil: [ ^ KSUnary operator: operator operand: self parseSign ].
	^ self parsePostfix
]

{ #category : 'parsing' }
KSExpressionParser >> parseSizeOf [

	| name |
	name := self nextName.
	^ KSSizeOf typeName: self parseTypeBetweenAngles isInBits: name = 'bitsizeof'
]

{ #category : 'parsing' }
KSExpressionParser >> parseString [
	"Texts that follow one another are one text."

	| text |
	text := ''.
	[ self current kind = #string ] whileTrue: [
			text := text , self current value.
			index := index + 1 ].
	^ KSLiteral value: text
]

{ #category : 'parsing' }
KSExpressionParser >> parseTernary [

	| condition whenTrue |
	condition := self parseOr.
	(self accept: '?') ifFalse: [ ^ condition ].
	whenTrue := self parseTernary.
	self expect: ':'.
	^ KSTernary condition: condition then: whenTrue else: self parseTernary
]

{ #category : 'parsing' }
KSExpressionParser >> parseTypeBetweenAngles [

	| result |
	self expect: '<'.
	result := self parseTypeName.
	self expect: '>'.
	^ result
]

{ #category : 'parsing' }
KSExpressionParser >> parseTypeCall [

	| name arguments |
	name := self parseTypeName.
	arguments := self parseArguments.
	^ arguments ifNil: [ name ] ifNotNil: [ name withArguments: arguments ]
]

{ #category : 'parsing' }
KSExpressionParser >> parseTypeName [

	| isAbsolute names isArray |
	isAbsolute := self accept: '::'.
	names := self parseNamesSeparatedBy: '::'.
	isArray := self accept: '['.
	isArray ifTrue: [ self expect: ']' ].
	^ KSTypeName
		  names: names
		  isAbsolute: isAbsolute
		  isArray: isArray
		  arguments: #(  )
]

{ #category : 'initialization' }
KSExpressionParser >> tokens: anArray [

	tokens := anArray.
	index := 1
]
