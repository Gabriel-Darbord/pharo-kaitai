"
I am a YAML node with its path in the file. The builder asks me for what a description must have at that place, and I report what is there instead.

	section := KSSection on: (KSYamlReader read: 'seq: [{id: len, type: u1}]') in: 'a.ksy' problems: KSProblemList new.
	((section at: 'seq') items first at: 'id') text       ""'len'""
	((section at: 'seq') items first at: 'id') path       ""'/seq/0/id'""
"
Class {
	#name : 'KSSection',
	#superclass : 'Object',
	#instVars : [
		'node',
		'path',
		'fileName',
		'problems'
	],
	#category : 'Kaitai-Core-Loading',
	#package : 'Kaitai-Core',
	#tag : 'Loading'
}

{ #category : 'testing' }
KSSection class >> isName: aString [
	"Answer whether a text has the form that all names of a description have."

	^ aString isNotEmpty and: [
			  (aString first between: $a and: $z) and: [
				  aString allSatisfy: [ :each | (each between: $a and: $z) or: [ (each between: $0 and: $9) or: [ each = $_ ] ] ] ] ]
]

{ #category : 'instance creation' }
KSSection class >> on: aNode in: aFileName problems: aProblemList [
	"Answer the section of a whole file."

	^ self
		  on: aNode
		  path: ''
		  in: aFileName
		  problems: aProblemList
]

{ #category : 'instance creation' }
KSSection class >> on: aNode path: aPath in: aFileName problems: aProblemList [

	^ self new
		  setNode: aNode
		  path: aPath
		  fileName: aFileName
		  problems: aProblemList
]

{ #category : 'checking' }
KSSection >> allowKeys: aCollection [
	"Refuse any other key. Those that start with `-` are for other tools."

	self entriesDo: [ :key :section |
			((aCollection includes: key text) or: [ key text beginsWith: '-' ]) ifFalse: [
				section fail: 'unknown key, expected one of: ' , (', ' join: aCollection sorted) ] ]
]

{ #category : 'navigating' }
KSSection >> at: aKey [
	"Answer the section below a key. I know already that I have the key."

	^ self child: (node at: aKey) named: aKey
]

{ #category : 'navigating' }
KSSection >> at: aKey do: aBlock [
	"Answer the value of aBlock for the section below a key, or nil when there is no such key."

	^ (self includes: aKey)
		  ifTrue: [ aBlock value: (self at: aKey) ]
		  ifFalse: [ nil ]
]

{ #category : 'checking' }
KSSection >> beMap [

	node isMap ifFalse: [ ^ self failExpecting: 'a map' ]
]

{ #category : 'reading' }
KSSection >> boolean [

	| value |
	value := node isScalar
		         ifTrue: [ node value ]
		         ifFalse: [ nil ].
	^ (value == true or: [ value == false ])
		  ifTrue: [ value ]
		  ifFalse: [ self failExpecting: '`true` or `false`' ]
]

{ #category : 'reading' }
KSSection >> byte [

	| value |
	value := node isScalar
		         ifTrue: [ node value ]
		         ifFalse: [ nil ].
	^ (value isInteger and: [ value between: 0 and: 255 ])
		  ifTrue: [ value ]
		  ifFalse: [ self failExpecting: 'an integer from 0 to 255' ]
]

{ #category : 'checking' }
KSSection >> checkName: aString [

	(self class isName: aString) ifFalse: [
			^ self fail: 'expected a name of small letters, digits and `_` that starts with a letter, found '
				  , (aString printString truncateWithElipsisTo: 60) ].
	^ aString
]

{ #category : 'navigating' }
KSSection >> child: aNode named: aName [

	^ self class
		  on: aNode
		  path: (String streamContents: [ :stream | stream << path << '/' << aName ])
		  in: fileName
		  problems: problems
]

{ #category : 'navigating' }
KSSection >> entriesDo: aBlock [
	"Evaluate aBlock with the node of each key and the section below it."

	self beMap.
	node keysAndValuesDo: [ :key :each |
			key isScalar ifFalse: [ ^ self fail: 'expected a text as key, found ' , key kind ].
			aBlock value: key value: (self child: each named: key text) ]
]

{ #category : 'reading' }
KSSection >> expression [
	"Answer the KSExpression I must be. It knows its path."

	^ self expressionFrom: node
]

{ #category : 'reading' }
KSSection >> expressionFrom: aNode [

	| text |
	text := self expressionTextOf: aNode.
	^ self parse: [ (KSExpressionParser parse: text) source: text ]
]

{ #category : 'reading' }
KSSection >> expressionTextOf: aNode [

	| value |
	(aNode isScalar and: [ aNode isNull not ]) ifFalse: [ ^ self failExpecting: 'an expression' ].
	value := aNode value.
	^ (value isInteger or: [ value == true or: [ value == false ] ])
		  ifTrue: [ value printString ]
		  ifFalse: [ aNode text ]
]

{ #category : 'problems' }
KSSection >> fail: aString [
	"Report an error here and leave the part of the description that needs me."

	^ KSProblemFound new
		  problem: (KSProblem error: aString at: self path in: fileName);
		  signal
]

{ #category : 'problems' }
KSSection >> failExpecting: aString [

	^ self fail: (String streamContents: [ :stream | stream << 'expected ' << aString << ', found ' << node kind ])
]

{ #category : 'accessing' }
KSSection >> fileName [

	^ fileName
]

{ #category : 'problems' }
KSSection >> guard: aBlock [
	"Evaluate aBlock, with me if it takes an argument. When it fails, keep the problem and answer nil, so that the next part is looked at."

	^ problems during: [ aBlock cull: self ]
]

{ #category : 'reading' }
KSSection >> identifier [
	"Answer the text I must be, which has to be a name."

	^ self checkName: self text
]

{ #category : 'navigating' }
KSSection >> includes: aKey [

	^ node isMap and: [ node includesKey: aKey ]
]

{ #category : 'navigating' }
KSSection >> items [
	"Answer a section for each item of a list."

	node isSequence ifFalse: [ ^ self failExpecting: 'a list' ].
	^ node items collectWithIndex: [ :each :index | self child: each named: (index - 1) printString ]
]

{ #category : 'reading' }
KSSection >> keyExpression: aKeyNode [
	"Answer the KSExpression that a key of a map stands for. I am the section below that key."

	^ self expressionFrom: aKeyNode
]

{ #category : 'accessing' }
KSSection >> name [
	"Answer the last segment of my path, which is the key or the index I stand at."

	^ path copyAfterLast: $/
]

{ #category : 'accessing' }
KSSection >> node [

	^ node
]

{ #category : 'reading' }
KSSection >> parse: aBlock [

	^ [ aBlock value path: self path ]
		  on: KSExpressionError
		  do: [ :error | self fail: error problem ]
]

{ #category : 'accessing' }
KSSection >> path [
	"Answer my path in the file. That of the whole file is '/'."

	^ path ifEmpty: [ '/' ]
]

{ #category : 'initialization' }
KSSection >> setNode: aNode path: aPath fileName: aFileName problems: aProblemList [

	node := aNode.
	path := aPath.
	fileName := aFileName.
	problems := aProblemList
]

{ #category : 'reading' }
KSSection >> text [
	"Answer the text I must be."

	(node isScalar and: [ node isText ]) ifFalse: [ ^ self failExpecting: 'a text' ].
	^ node text
]

{ #category : 'reading' }
KSSection >> typeName [
	"Answer the KSTypeName I must be, with its arguments."

	^ self parse: [ KSExpressionParser parseTypeName: self text ]
]

{ #category : 'problems' }
KSSection >> warn: aString [

	problems add: (KSProblem warning: aString at: self path in: fileName)
]
