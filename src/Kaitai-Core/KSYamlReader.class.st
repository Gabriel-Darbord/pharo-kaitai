"
I read the part of YAML that descriptions of Kaitai Struct are written in, into KSYamlNodes that know their line and column.

	KSYamlReader read: 'meta: {id: png}'

I am no general YAML reader. I know block and flow mappings and sequences, plain scalars on one or several lines, quoted scalars, block scalars and comments, in one document. Everything else is an error that says where it stands: anchors, aliases, tags, directives, `?` keys, several documents. A key that appears twice in a mapping is an error too.

My methods named read... start at the first character of what they read and stop behind its last one. `lineStart` is the index of the first character of the current line, so the difference with `position` is the indentation.
"
Class {
	#name : 'KSYamlReader',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position',
		'line',
		'lineStart'
	],
	#category : 'Kaitai-Core-Yaml',
	#package : 'Kaitai-Core',
	#tag : 'Yaml'
}

{ #category : 'reading' }
KSYamlReader class >> read: aString [
	"Answer the node of the one document in a text, or signal a KSYamlError."

	^ self new read: aString
]

{ #category : 'nodes' }
KSYamlReader >> at: aLine column: aColumn new: aClass [

	^ aClass new line: aLine column: aColumn
]

{ #category : 'scanning' }
KSYamlReader >> atEnd [

	^ position > source size
]

{ #category : 'scanning' }
KSYamlReader >> checkIndentation [
	"A tab has no width that all programs agree on."

	lineStart to: position - 1 do: [ :index |
			(source at: index) = Character tab ifTrue: [
				^ self fail: 'expected spaces as indentation, found a tab' at: line column: index - lineStart + 1 ] ]
]

{ #category : 'errors' }
KSYamlReader >> checkKey: aNode in: aMap [

	(aNode isScalar and: [ aMap includesKey: aNode text ]) ifTrue: [
			^ self
				  fail: (String streamContents: [ :stream | stream << 'found the key ' << aNode text printString << ' for the second time' ])
				  at: aNode line
				  column: aNode column ]
]

{ #category : 'errors' }
KSYamlReader >> checkPlainStart: aCharacter [

	aCharacter = $& ifTrue: [ ^ self fail: 'anchors are not supported' ].
	aCharacter = $* ifTrue: [ ^ self fail: 'aliases are not supported' ].
	aCharacter = $! ifTrue: [ ^ self fail: 'tags are not supported' ].
	('@`%,]}' includes: aCharacter) ifTrue: [ ^ self fail: 'a value cannot start with ' , aCharacter asString printString ]
]

{ #category : 'reading flows' }
KSYamlReader >> endsFlowScalarFrom: start [

	| character |
	character := self peek.
	(character = Character lf or: [ ',[]{}' includes: character ]) ifTrue: [ ^ true ].
	character = $: ifTrue: [ ^ (self isBlankAt: 1) or: [ ',[]{}' includes: (self peekAt: 1) ] ].
	^ character = $# and: [ position > start and: [ self isBlankAt: -1 ] ]
]

{ #category : 'errors' }
KSYamlReader >> fail: aString [

	^ self fail: aString at: line column: self indentation + 1
]

{ #category : 'errors' }
KSYamlReader >> fail: aString at: aLine column: aColumn [

	^ KSYamlError new
		  line: aLine column: aColumn problem: aString;
		  signal
]

{ #category : 'scanning' }
KSYamlReader >> finishLine [
	"Go to the next line with content. Nothing but a comment may be left on the current one."

	self skipSpaces.
	self skipComment.
	(self peek = Character lf or: [ self isFirstOnLine ]) ifFalse: [ ^ self fail: 'expected the end of the line' ].
	self skipBlanks
]

{ #category : 'reading scalars' }
KSYamlReader >> foldQuotedOn: aStream [

	| empty written |
	written := aStream contents trimRight.
	aStream
		reset;
		nextPutAll: written.
	empty := -1.
	[ self atEnd not and: [ self peek = Character lf ] ] whileTrue: [
			self nextLine.
			self skipSpaces.
			empty := empty + 1 ].
	self writeFold: empty on: aStream
]

{ #category : 'reading blocks' }
KSYamlReader >> folds: lines at: index [
	"Answer whether the line end behind a line disappears. It stays next to lines that are indented further, and one stays for every empty line."

	| current |
	current := lines at: index.
	(current isEmpty or: [ current first isSeparator ]) ifTrue: [ ^ false ].
	^ (lines copyFrom: index + 1 to: lines size)
		  detect: [ :each | each isNotEmpty ]
		  ifFound: [ :each | each first isSeparator not ]
		  ifNone: [ true ]
]

{ #category : 'reading scalars' }
KSYamlReader >> goToContinuationAbove: anIndentation writingOn: aStream [
	"Go to the next line of a plain scalar and write what joins it to the line before: a space, or a line end for each empty line. Stay here when the scalar ends."

	| oldPosition oldLine oldStart empty |
	self peek = $# ifTrue: [ ^ false ].
	oldPosition := position.
	oldLine := line.
	oldStart := lineStart.
	self skipSpaces.
	empty := -1.
	[ self atEnd not and: [ self peek = Character lf ] ] whileTrue: [
			self nextLine.
			self skipSpaces.
			empty := empty + 1 ].
	(empty >= 0 and: [
			 self atEnd not and: [
				 self indentation > anIndentation and: [ self peek ~= $# and: [ ((self isMarker: '---') or: [ self isMarker: '...' ]) not ] ] ] ])
		ifFalse: [
				position := oldPosition.
				line := oldLine.
				lineStart := oldStart.
				^ false ].
	self writeFold: empty on: aStream.
	^ true
]

{ #category : 'scanning' }
KSYamlReader >> hasEntryAt: aColumn [
	"Answer whether another entry of a block follows. Its position is that of the first one."

	self atEnd ifTrue: [ ^ false ].
	self indentation > aColumn ifTrue: [ ^ self fail: 'this line is indented too far' ].
	^ self indentation = aColumn and: [ ((self isMarker: '...') or: [ self isMarker: '---' ]) not ]
]

{ #category : 'scanning' }
KSYamlReader >> indentation [

	^ position - lineStart
]

{ #category : 'scanning' }
KSYamlReader >> isAtColon [

	self skipSpaces.
	^ self peek = $: and: [ self isBlankAt: 1 ]
]

{ #category : 'scanning' }
KSYamlReader >> isBlankAt: anOffset [

	| character |
	character := self peekAt: anOffset.
	^ character = Character space or: [ character = Character lf or: [ character = Character tab ] ]
]

{ #category : 'scanning' }
KSYamlReader >> isFirstOnLine [

	^ (source copyFrom: lineStart to: position - 1) allSatisfy: [ :each | each = Character space ]
]

{ #category : 'scanning' }
KSYamlReader >> isMarker: aString [
	"Answer whether the document marker '---' or '...' stands here."

	^ self indentation = 0 and: [
		  (source copyFrom: (position min: source size + 1) to: (position + 2 min: source size)) = aString and: [ self isBlankAt: 3 ] ]
]

{ #category : 'reading blocks' }
KSYamlReader >> join: lines isFolded: isFolded chomp: aCharacter [

	| last |
	last := lines findLast: [ :each | each isNotEmpty ].
	^ String streamContents: [ :out |
			  1 to: last do: [ :index |
					  out << (lines at: index).
					  index < last ifTrue: [
							  (isFolded and: [ self folds: lines at: index ])
								  ifTrue: [ (lines at: index + 1) ifNotEmpty: [ out space ] ]
								  ifFalse: [ out lf ] ] ].
			  aCharacter = $- ifFalse: [
					  last > 0 ifTrue: [ out lf ].
					  aCharacter = $+ ifTrue: [ lines size - last timesRepeat: [ out lf ] ] ] ]
]

{ #category : 'reading scalars' }
KSYamlReader >> leaveQuotes [
	"Go behind the closing quote. Answer false: what stands between quotes is not plain."

	position := position + 1.
	^ false
]

{ #category : 'nodes' }
KSYamlReader >> newNode: aClass [

	^ self at: line column: self indentation + 1 new: aClass
]

{ #category : 'nodes' }
KSYamlReader >> newNothing [

	^ (self newNode: KSYamlScalar) text: '' isPlain: true
]

{ #category : 'scanning' }
KSYamlReader >> nextLine [
	"Go behind the line end at my position."

	position := position + 1.
	line := line + 1.
	lineStart := position
]

{ #category : 'scanning' }
KSYamlReader >> peek [
	"Answer the character at my position, or a line end when there is none."

	^ self peekAt: 0
]

{ #category : 'scanning' }
KSYamlReader >> peekAt: anOffset [

	| index |
	index := position + anOffset.
	^ index > source size
		  ifTrue: [ Character lf ]
		  ifFalse: [ source at: index ]
]

{ #category : 'reading' }
KSYamlReader >> read: aString [

	| node |
	source := aString withLineEndings: String lf.
	position := 1.
	line := 1.
	lineStart := 1.
	(source isNotEmpty and: [ source first asInteger = 16rFEFF ]) ifTrue: [
			position := 2.
			lineStart := 2 ].
	self skipBlanks.
	self peek = $% ifTrue: [ ^ self fail: 'directives are not supported' ].
	(self isMarker: '---') ifTrue: [
			position := position + 3.
			self skipBlanks ].
	node := self readBlockAbove: -1.
	self skipBlanks.
	(self isMarker: '...') ifTrue: [
			position := position + 3.
			self skipBlanks ].
	self atEnd ifFalse: [ ^ self fail: 'expected the end of the document' ].
	^ node
]

{ #category : 'reading blocks' }
KSYamlReader >> readBlockAbove: anIndentation [
	"Read the node that starts here. It belongs to a node of this indentation, so it has to stand further to the right. When it does not, there is no node."

	^ self readNodeAbove: anIndentation isInline: false
]

{ #category : 'reading blocks' }
KSYamlReader >> readBlockLinesAbove: anIndentation width: aWidth [
	"Answer the lines of a block scalar without their indentation, which is that of the first line with content. Stop at the line end before the next node."

	| lines width |
	lines := OrderedCollection new.
	width := aWidth.
	[ self atEnd ] whileFalse: [
			| start end content |
			start := position + 1.
			end := (source indexOf: Character lf startingAt: start) - 1.
			end < 0 ifTrue: [ end := source size ].
			content := source copyFrom: start to: end.
			(content allSatisfy: [ :each | each = Character space ])
				ifTrue: [ lines add: (width ifNil: [ '' ] ifNotNil: [ content allButFirst: (width min: content size) ]) ]
				ifFalse: [
						| own |
						own := (content findFirst: [ :each | each ~= Character space ]) - 1.
						own <= anIndentation ifTrue: [ ^ lines ].
						width ifNil: [ width := own ].
						own < width ifTrue: [ ^ lines ].
						lines add: (content allButFirst: width) ].
			self nextLine.
			position := end + 1 ].
	^ lines
]

{ #category : 'reading blocks' }
KSYamlReader >> readBlockMapFrom: aKey column: aColumn [
	"Read the entries of a mapping. Its first key was read already, and its colon stands here."

	| map key |
	map := self at: aKey line column: aKey column new: KSYamlMap.
	key := aKey.
	[
		self checkKey: key in: map.
		position := position + 1.
		map at: key put: (self readValueAt: aColumn).
		self finishLine.
		self hasEntryAt: aColumn ] whileTrue: [
			| start |
			(self peek = $- and: [ self isBlankAt: 1 ]) ifTrue: [ ^ self fail: 'expected a key, found a list' ].
			start := line.
			key := self readScalarOrFlowAbove: self indentation.
			(line = start and: [ self isAtColon ]) ifFalse: [ ^ self fail: 'expected `:` after a key' at: key line column: key column ] ].
	^ map
]

{ #category : 'reading blocks' }
KSYamlReader >> readBlockScalarAbove: anIndentation [
	"Read a scalar that starts with `|`, which keeps the line ends, or with `>`, which folds them."

	| node isFolded chomp width lines |
	node := self newNode: KSYamlScalar.
	isFolded := self peek = $>.
	position := position + 1.
	[ self isBlankAt: 0 ] whileFalse: [
			self peek isDigit ifTrue: [ width := (anIndentation max: 0) + self peek digitValue ].
			('+-' includes: self peek) ifTrue: [ chomp := self peek ].
			(self peek isDigit or: [ '+-' includes: self peek ]) ifFalse: [ ^ self fail: 'expected the end of the line after `|` or `>`' ].
			position := position + 1 ].
	self skipSpaces.
	self skipComment.
	self peek = Character lf ifFalse: [ ^ self fail: 'expected the end of the line after `|` or `>`' ].
	lines := self readBlockLinesAbove: anIndentation width: width.
	^ node text: (self join: lines isFolded: isFolded chomp: chomp) isPlain: false
]

{ #category : 'reading blocks' }
KSYamlReader >> readBlockSequence [

	| sequence column |
	sequence := self newNode: KSYamlSequence.
	column := self indentation.
	[
		position := position + 1.
		self skipBlanks.
		sequence add: (self readBlockAbove: column).
		self finishLine.
		self atEnd not and: [
			self indentation >= column and: [ (self hasEntryAt: column) and: [ self peek = $- and: [ self isBlankAt: 1 ] ] ] ] ] whileTrue.
	^ sequence
]

{ #category : 'reading scalars' }
KSYamlReader >> readCode: size on: aStream [

	| code |
	code := 0.
	2 to: size + 1 do: [ :each |
			| digit |
			digit := (self peekAt: each) digitValue.
			(digit between: 0 and: 15) ifFalse: [
				^ self fail: (String streamContents: [ :stream | stream << 'expected ' << size printString << ' hexadecimal digits' ]) ].
			code := code * 16 + digit ].
	code > 16r10FFFF ifTrue: [ ^ self fail: 'no character has this code' ].
	aStream nextPut: (Character value: code).
	position := position + size + 2
]

{ #category : 'reading scalars' }
KSYamlReader >> readDoubleQuoted [

	| node |
	node := self newNode: KSYamlScalar.
	position := position + 1.
	^ node
		  text: (String streamContents: [ :out |
					   [ self peek = $" ] whileFalse: [
							   self peek = $\
								   ifTrue: [ self readEscapeOn: out ]
								   ifFalse: [ self readQuotedCharacterOn: out of: node ] ] ])
		  isPlain: self leaveQuotes
]

{ #category : 'reading scalars' }
KSYamlReader >> readEscapeOn: aStream [

	| character index |
	character := self peekAt: 1.
	character = Character lf ifTrue: [
			position := position + 1.
			self nextLine.
			^ self skipSpaces ].
	#( $x 2 $u 4 $U 8 ) pairsDo: [ :letter :size | character = letter ifTrue: [ ^ self readCode: size on: aStream ] ].
	index := '0abtnvfre"/\ N_LP' indexOf: character.
	index = 0 ifTrue: [ ^ self fail: 'unknown escape \' , character asString ].
	aStream nextPut: (Character value: (#( 0 7 8 9 10 11 12 13 27 34 47 92 32 133 160 8232 8233 ) at: index)).
	position := position + 2
]

{ #category : 'reading flows' }
KSYamlReader >> readFlowEntry [
	"Read an entry of a list. `a: b` between the commas is a map with one key."

	| node map |
	node := self readFlowNode.
	self skipBlanks.
	self peek = $: ifFalse: [ ^ node ].
	map := self at: node line column: node column new: KSYamlMap.
	self checkKey: node in: map.
	map at: node put: self readFlowValue.
	^ map
]

{ #category : 'reading flows' }
KSYamlReader >> readFlowMap [

	| map |
	map := self newNode: KSYamlMap.
	self readFlowUntil: $} of: map do: [
			| key |
			key := self readFlowNode.
			self checkKey: key in: map.
			map at: key put: self readFlowValue ].
	^ map
]

{ #category : 'reading flows' }
KSYamlReader >> readFlowNode [

	| character node text |
	character := self peek.
	('[{"''' includes: character) ifTrue: [ ^ self readScalarOrFlowAbove: -1 ].
	self checkPlainStart: character.
	node := self newNode: KSYamlScalar.
	text := String streamContents: [ :out |
			        out << self scanFlowLine.
			        [ self peek = Character lf and: [ self goToContinuationAbove: -1 writingOn: out ] ] whileTrue: [
				        out << self scanFlowLine ] ].
	^ node text: text trimRight isPlain: true
]

{ #category : 'reading flows' }
KSYamlReader >> readFlowSequence [

	| sequence |
	sequence := self newNode: KSYamlSequence.
	self readFlowUntil: $] of: sequence do: [ sequence add: self readFlowEntry ].
	^ sequence
]

{ #category : 'reading flows' }
KSYamlReader >> readFlowUntil: aCharacter of: aNode do: aBlock [
	"Evaluate aBlock at every entry of a list or map between brackets. A comma may follow the last one."

	position := position + 1.
	[
		self skipFlowBlanksOf: aNode.
		self peek = aCharacter ] whileFalse: [
			aBlock value.
			self skipFlowBlanksOf: aNode.
			self peek = $,
				ifTrue: [ position := position + 1 ]
				ifFalse: [
						self peek = aCharacter ifFalse: [
							^ self fail: (String streamContents: [ :stream | stream << 'expected `,` or `' << aCharacter asString << '`' ]) ] ] ].
	position := position + 1
]

{ #category : 'reading flows' }
KSYamlReader >> readFlowValue [
	"Read what follows a key between brackets. A key may stand alone."

	self skipBlanks.
	self peek = $: ifFalse: [ ^ self newNothing ].
	position := position + 1.
	self skipBlanks.
	(',]}' includes: self peek) ifTrue: [ ^ self newNothing ].
	^ self readFlowNode
]

{ #category : 'reading blocks' }
KSYamlReader >> readNodeAbove: anIndentation isInline: isInline [
	"A node is inline when it follows a key on the same line. No block mapping or sequence can start there."

	| character node startLine column |
	(self atEnd or: [ self indentation <= anIndentation ]) ifTrue: [ ^ self newNothing ].
	((self isMarker: '...') or: [ self isMarker: '---' ]) ifTrue: [ ^ self newNothing ].
	character := self peek.
	(character = $- and: [ self isBlankAt: 1 ]) ifTrue: [
			isInline ifTrue: [ ^ self fail: 'a list cannot start on the line of its key' ].
			^ self readBlockSequence ].
	(character = $? and: [ self isBlankAt: 1 ]) ifTrue: [ ^ self fail: 'keys with `?` are not supported' ].
	(character = $| or: [ character = $> ]) ifTrue: [ ^ self readBlockScalarAbove: anIndentation ].
	startLine := line.
	column := self indentation.
	node := self readScalarOrFlowAbove: anIndentation.
	line = startLine ifFalse: [ ^ node ].
	self isAtColon ifFalse: [ ^ node ].
	isInline ifTrue: [ ^ self fail: 'mapping values are not allowed here' ].
	^ self readBlockMapFrom: node column: column
]

{ #category : 'reading scalars' }
KSYamlReader >> readPlainAbove: anIndentation [
	"Read a scalar without quotes. It goes on with every following line that is indented further than the node it belongs to."

	| node text |
	node := self newNode: KSYamlScalar.
	text := String streamContents: [ :out |
			        out << self scanPlainLine.
			        self isAtColon ifFalse: [
					        [ self goToContinuationAbove: anIndentation writingOn: out ] whileTrue: [
							        out << self scanPlainLine.
							        self isAtColon ifTrue: [ ^ self fail: 'mapping values are not allowed here' ] ] ] ].
	^ node text: text isPlain: true
]

{ #category : 'reading scalars' }
KSYamlReader >> readQuotedCharacterOn: aStream of: aNode [
	"Copy one character of a quoted scalar. A line end folds with the blanks around it."

	self atEnd ifTrue: [ ^ self fail: 'the quote that opens here is never closed' at: aNode line column: aNode column ].
	self peek = Character lf ifTrue: [ ^ self foldQuotedOn: aStream ].
	aStream nextPut: self peek.
	position := position + 1
]

{ #category : 'reading blocks' }
KSYamlReader >> readScalarOrFlowAbove: anIndentation [

	| character |
	character := self peek.
	character = $[ ifTrue: [ ^ self readFlowSequence ].
	character = ${ ifTrue: [ ^ self readFlowMap ].
	character = $" ifTrue: [ ^ self readDoubleQuoted ].
	character = $' ifTrue: [ ^ self readSingleQuoted ].
	self checkPlainStart: character.
	^ self readPlainAbove: anIndentation
]

{ #category : 'reading scalars' }
KSYamlReader >> readSingleQuoted [

	| node |
	node := self newNode: KSYamlScalar.
	position := position + 1.
	^ node
		  text: (String streamContents: [ :out |
					   [ self peek = $' and: [ (self peekAt: 1) ~= $' ] ] whileFalse: [
							   self peek = $' ifTrue: [ position := position + 1 ].
							   self readQuotedCharacterOn: out of: node ] ])
		  isPlain: self leaveQuotes
]

{ #category : 'reading blocks' }
KSYamlReader >> readValueAt: aColumn [
	"Read what follows the colon of a key that stands at a column."

	| start |
	start := line.
	self skipBlanks.
	line = start ifTrue: [ ^ self readNodeAbove: aColumn isInline: true ].
	"A list may stand below its key without being indented."
	(self indentation = aColumn and: [ self atEnd not and: [ self peek = $- and: [ self isBlankAt: 1 ] ] ]) ifTrue: [
		^ self readBlockSequence ].
	^ self readBlockAbove: aColumn
]

{ #category : 'reading flows' }
KSYamlReader >> scanFlowLine [
	"Answer the part of a plain scalar between brackets that stands on this line."

	| start end |
	start := position.
	end := position.
	[ self endsFlowScalarFrom: start ] whileFalse: [
			(self isBlankAt: 0) ifFalse: [ end := position + 1 ].
			position := position + 1 ].
	^ source copyFrom: start to: end - 1
]

{ #category : 'reading scalars' }
KSYamlReader >> scanPlainLine [
	"Answer the part of a plain scalar that stands on this line, without the blanks behind it."

	| start end |
	start := position.
	end := position.
	[
		| character |
		character := self peek.
		character = Character lf or: [
			(character = $: and: [ self isBlankAt: 1 ]) or: [ character = $# and: [ position > start and: [ self isBlankAt: -1 ] ] ] ] ]
		whileFalse: [
				(self isBlankAt: 0) ifFalse: [ end := position + 1 ].
				position := position + 1 ].
	position := end.
	^ source copyFrom: start to: end - 1
]

{ #category : 'scanning' }
KSYamlReader >> skipBlanks [
	"Go to the next character that is no blank, line end or comment."

	| start |
	start := line.
	[
		self skipSpaces.
		self skipComment.
		self atEnd not and: [ self peek = Character lf ] ] whileTrue: [ self nextLine ].
	(line = start or: [ self atEnd ]) ifFalse: [ self checkIndentation ]
]

{ #category : 'scanning' }
KSYamlReader >> skipComment [

	self peek = $# ifFalse: [ ^ self ].
	(position = lineStart or: [ self isBlankAt: -1 ]) ifFalse: [ ^ self ].
	[ self peek = Character lf ] whileFalse: [ position := position + 1 ]
]

{ #category : 'reading flows' }
KSYamlReader >> skipFlowBlanksOf: aNode [

	self skipBlanks.
	self atEnd ifTrue: [ ^ self fail: 'the bracket that opens here is never closed' at: aNode line column: aNode column ]
]

{ #category : 'scanning' }
KSYamlReader >> skipSpaces [

	[ self peek = Character space or: [ self peek = Character tab ] ] whileTrue: [ position := position + 1 ]
]

{ #category : 'reading scalars' }
KSYamlReader >> writeFold: anInteger on: aStream [
	"Lines are joined by a space. Empty lines between them stand for line ends."

	anInteger = 0
		ifTrue: [ aStream space ]
		ifFalse: [ anInteger timesRepeat: [ aStream lf ] ]
]
