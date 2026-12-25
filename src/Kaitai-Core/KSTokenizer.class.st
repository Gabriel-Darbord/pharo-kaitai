"
I split the text of an expression into KSTokens.

	KSTokenizer tokensOf: 'len + 0x10'

I decide what numbers, names and quoted texts look like. Names start with a small letter or `_`.
"
Class {
	#name : 'KSTokenizer',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'tokenizing' }
KSTokenizer class >> tokensOf: aString [
	"Answer the tokens of an expression. The last one is of the kind #end."

	^ self new tokensOf: aString
]

{ #category : 'tokenizing' }
KSTokenizer >> copyCharacterOn: aStream from: start [

	position > source size ifTrue: [ ^ self failUnclosed: start ].
	self peek = $\
		ifTrue: [ self copyEscapeOn: aStream ]
		ifFalse: [
				aStream nextPut: self peek.
				position := position + 1 ]
]

{ #category : 'tokenizing' }
KSTokenizer >> copyCode: size radix: radix on: aStream [
	"Copy the character for up to three octal, or exactly four hexadecimal digits."

	| code count |
	code := 0.
	count := 0.
	[ count < size and: [ self peek digitValue between: 0 and: radix - 1 ] ] whileTrue: [
			code := code * radix + self peek digitValue.
			count := count + 1.
			position := position + 1 ].
	(radix = 16 and: [ count < size ]) ifTrue: [ ^ self fail: 'expected 4 hexadecimal digits' ].
	aStream nextPut: (Character value: code)
]

{ #category : 'tokenizing' }
KSTokenizer >> copyEscapeOn: aStream [

	| character place |
	character := self peekAt: 1.
	character = $u ifTrue: [
			position := position + 2.
			^ self copyCode: 4 radix: 16 on: aStream ].
	(character digitValue between: 0 and: 7) ifTrue: [
			position := position + 1.
			^ self copyCode: 3 radix: 8 on: aStream ].
	place := 'abtnvfre"''\' indexOf: character.
	place = 0 ifTrue: [
		^ self fail: (String streamContents: [ :stream | stream << 'unknown escape `\' << character asString << '`' ]) ].
	aStream nextPut: (Character value: (#( 7 8 9 10 11 12 13 27 34 39 92 ) at: place)).
	position := position + 2
]

{ #category : 'errors' }
KSTokenizer >> fail: aString [

	^ KSExpressionError signal: (String streamContents: [ :stream | stream << aString << ' at position ' << position printString ])
]

{ #category : 'errors' }
KSTokenizer >> failUnclosed: start [

	position := start.
	^ self fail: 'expected a closing quote for the text that starts'
]

{ #category : 'scanning' }
KSTokenizer >> isLetter: aCharacter [
	"Capital letters are read as part of a name, to refuse the whole of it."

	^ aCharacter = $_ or: [ aCharacter isLetter and: [ aCharacter asInteger < 128 ] ]
]

{ #category : 'tokenizing' }
KSTokenizer >> nextBraces [

	| open |
	open := position.
	position := position + 1.
	^ Array streamContents: [ :out |
			  [
				  self skipBlanks.
				  self peek = $} ] whileFalse: [
					  position > source size ifTrue: [
							  position := open.
							  ^ self fail: 'expected `}` for the brace that opens' ].
					  out nextPut: self nextToken ].
			  out nextPut: (KSToken kind: #end value: nil position: position).
			  position := position + 1 ]
]

{ #category : 'tokenizing' }
KSTokenizer >> nextDecimal [
	"A number with a point or an exponent is a float."

	| start value isFloat |
	start := position.
	isFloat := false.
	value := self peek = $.
		         ifTrue: [ 0 ]
		         ifFalse: [ self nextDigits: 10 ].
	(self peek = $. and: [ (self isLetter: (self peekAt: 1)) not ]) ifTrue: [
			isFloat := true.
			position := position + 1.
			self skipDigits ].
	(self peek asLowercase = $e and: [
		 (self peekAt: 1) isDigit or: [ ('+-' includes: (self peekAt: 1)) and: [ (self peekAt: 2) isDigit ] ] ]) ifTrue: [
			isFloat := true.
			position := position + 2.
			self skipDigits ].
	isFloat ifTrue: [ ^ KSNumberText float: ((source copyFrom: start to: position - 1) copyWithout: $_) ].
	((source at: start) = $0 and: [ position > (start + 1) ]) ifTrue: [
			position := start.
			^ self fail: 'a decimal number cannot start with 0' ].
	^ value
]

{ #category : 'tokenizing' }
KSTokenizer >> nextDigits: radix [

	| value start |
	value := 0.
	start := position.
	[ self peek = $_ or: [ self peek digitValue between: 0 and: radix - 1 ] ] whileTrue: [
			self peek = $_ ifFalse: [ value := value * radix + self peek digitValue ].
			position := position + 1 ].
	start = position ifTrue: [ ^ self fail: 'expected digits in base ' , radix printString ].
	^ value
]

{ #category : 'tokenizing' }
KSTokenizer >> nextDoubleQuoted [

	| start |
	start := position.
	position := position + 1.
	^ String streamContents: [ :out |
			  [ self peek = $" ] whileFalse: [ self copyCharacterOn: out from: start ].
			  position := position + 1 ]
]

{ #category : 'tokenizing' }
KSTokenizer >> nextInterpolation [
	"Answer the parts of a text with braces: texts, and for each pair of braces an array with the tokens between them."

	| start text |
	start := position.
	position := position + 2.
	text := WriteStream on: String new.
	^ Array streamContents: [ :parts |
			  [ self peek = $" ] whileFalse: [
					  self peek = ${
						  ifTrue: [
								  text position > 0 ifTrue: [ parts nextPut: text contents ].
								  text reset.
								  parts nextPut: self nextBraces ]
						  ifFalse: [ self copyCharacterOn: text from: start ] ].
			  position := position + 1.
			  text position > 0 ifTrue: [ parts nextPut: text contents ] ]
]

{ #category : 'tokenizing' }
KSTokenizer >> nextName [

	| start name |
	start := position.
	[ (self isLetter: self peek) or: [ self peek isDigit ] ] whileTrue: [ position := position + 1 ].
	name := source copyFrom: start to: position - 1.
	(name anySatisfy: [ :each | each isUppercase ]) ifTrue: [
			position := start.
			^ self fail:
				  (String streamContents: [ :stream |
					   stream << 'the name ' << name printString << ' is not made of small letters, digits and `_`' ]) ].
	^ name
]

{ #category : 'tokenizing' }
KSTokenizer >> nextNumber [

	| start value |
	start := position.
	self peek = $0 ifTrue: [
			#( $x 16 $b 2 $o 8 ) pairsDo: [ :letter :radix |
					(self peekAt: 1) asLowercase = letter ifTrue: [
							position := position + 2.
							value := self nextDigits: radix.
							^ KSToken kind: #number value: value position: start ] ] ].
	value := self nextDecimal.
	((self isLetter: self peek) or: [ self peek isDigit ]) ifTrue: [
		^ self fail: (String streamContents: [ :stream | stream << 'unexpected `' << self peek asString << '` in a number' ]) ].
	^ KSToken kind: #number value: value position: start
]

{ #category : 'tokenizing' }
KSTokenizer >> nextOperator [

	#( '<<' '>>' '==' '!=' '<=' '>=' '::' ) do: [ :each |
		(self peek = each first and: [ (self peekAt: 1) = each second ]) ifTrue: [ ^ self operator: each ] ].
	('+-*/%&|^~<>?:.,()[]' includes: self peek) ifTrue: [ ^ self operator: self peek asString ].
	self peek = ${ ifTrue: [ ^ self fail: 'unexpected `{`' ].
	^ self fail: 'unexpected ' , self peek asString printString
]

{ #category : 'tokenizing' }
KSTokenizer >> nextSingleQuoted [
	"There are no escapes between single quotes."

	| start |
	start := position.
	position := source indexOf: $' startingAt: start + 1.
	position = 0 ifTrue: [ ^ self failUnclosed: start ].
	position := position + 1.
	^ source copyFrom: start + 1 to: position - 2
]

{ #category : 'tokenizing' }
KSTokenizer >> nextToken [

	| character |
	character := self peek.
	character isDigit ifTrue: [ ^ self nextNumber ].
	(character = $. and: [ (self peekAt: 1) isDigit ]) ifTrue: [ ^ self nextNumber ].
	character = $" ifTrue: [ ^ self token: #string from: position value: [ self nextDoubleQuoted ] ].
	character = $' ifTrue: [ ^ self token: #string from: position value: [ self nextSingleQuoted ] ].
	(character = $f and: [ (self peekAt: 1) = $" ]) ifTrue: [
		^ self token: #interpolation from: position value: [ self nextInterpolation ] ].
	(self isLetter: character) ifTrue: [ ^ self token: #name from: position value: [ self nextName ] ].
	^ self nextOperator
]

{ #category : 'tokenizing' }
KSTokenizer >> operator: aString [

	| start |
	start := position.
	position := position + aString size.
	^ KSToken kind: #operator value: aString position: start
]

{ #category : 'scanning' }
KSTokenizer >> peek [

	^ self peekAt: 0
]

{ #category : 'scanning' }
KSTokenizer >> peekAt: anOffset [

	^ source at: position + anOffset ifAbsent: [ Character lf ]
]

{ #category : 'scanning' }
KSTokenizer >> skipBlanks [
	"A backslash at the end of a line joins it with the next one."

	[ self peek isSeparator or: [ self peek = $\ and: [ (self peekAt: 1) isSeparator ] ] ] whileTrue: [
			position > source size ifTrue: [ ^ self ].
			position := position + 1 ]
]

{ #category : 'scanning' }
KSTokenizer >> skipDigits [

	[ self peek isDigit or: [ self peek = $_ ] ] whileTrue: [ position := position + 1 ]
]

{ #category : 'tokenizing' }
KSTokenizer >> token: aSymbol from: start value: aBlock [

	^ KSToken kind: aSymbol value: aBlock value position: start
]

{ #category : 'tokenizing' }
KSTokenizer >> tokensOf: aString [

	source := aString.
	position := 1.
	^ Array streamContents: [ :out |
			  [
				  self skipBlanks.
				  position <= source size ] whileTrue: [ out nextPut: self nextToken ].
			  out nextPut: (KSToken kind: #end value: nil position: position) ]
]
