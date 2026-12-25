"
I check the part of YAML that descriptions use, and that everything else is refused with its line.
"
Class {
	#name : 'KSYamlReaderTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'running' }
KSYamlReaderTest >> assert: aString failsAt: aLine column: aColumn [

	self should: [ KSYamlReader read: aString ] raise: KSYamlError withExceptionDo: [ :error |
			self assert: error line equals: aLine.
			self assert: error column equals: aColumn ]
]

{ #category : 'tests' }
KSYamlReaderTest >> testAnchorsAreRefused [
	"Anchors and tags are parts of YAML that descriptions do not use."

	self should: [ KSYamlReader read: 'a: &x 1' ] raise: KSYamlError.
	self should: [ KSYamlReader read: 'a: *x' ] raise: KSYamlError.
	self should: [ KSYamlReader read: 'a: !!str 1' ] raise: KSYamlError
]

{ #category : 'tests' }
KSYamlReaderTest >> testBlockMapAndSequence [

	| seq |
	seq := (KSYamlReader read: 'seq:
  - id: a
    type: u1
  # a comment
  - id: b') at: 'seq'.
	self assert: seq isSequence.
	self assert: (seq items collect: [ :each | (each at: 'id') text ] as: Array) equals: #( 'a' 'b' )
]

{ #category : 'tests' }
KSYamlReaderTest >> testCommentNeedsABlankBefore [

	self assert: (self textAt: 'a' in: 'a: b#c # d') equals: 'b#c'
]

{ #category : 'tests' }
KSYamlReaderTest >> testDuplicateKeyIsRefused [

	self
		assert: 'id: a
id: b'
		failsAt: 2
		column: 1
]

{ #category : 'tests' }
KSYamlReaderTest >> testFlowCollections [

	| node |
	node := KSYamlReader read: 'a: [1, "two, three", {b: c}]'.
	self assert: (node at: 'a') items size equals: 3.
	self assert: (node at: 'a') items second text equals: 'two, three'
]

{ #category : 'tests' }
KSYamlReaderTest >> testFoldedBlockJoinsLines [

	self
		assert: (self textAt: 'doc' in: 'doc: >-
  one
  two
id: x')
		equals: 'one two'
]

{ #category : 'tests' }
KSYamlReaderTest >> testLiteralBlockKeepsLines [

	self
		assert: (self textAt: 'doc' in: 'doc: |
  one
    two

  three
id: x') lines
		equals: #( 'one' '  two' '' 'three' )
]

{ #category : 'tests' }
KSYamlReaderTest >> testNestedMappingInOneLineIsRefused [

	self assert: 'a: b: c' failsAt: 1 column: 5
]

{ #category : 'tests' }
KSYamlReaderTest >> testQuotedScalars [

	self assert: (self textAt: 'a' in: 'a: ''it''''s: # fine''') equals: 'it''s: # fine'.
	self assert: (self textAt: 'a' in: 'a: "tab\tx"') equals: 'tab<t>x' expandMacros.
	self assert: (self textAt: 'a' in: 'a: "\u00e9"') first asInteger equals: 16rE9
]

{ #category : 'tests' }
KSYamlReaderTest >> testSequenceAtTheColumnOfItsKey [

	self
		assert: ((KSYamlReader read: 'seq:
- a
- b
id: x') at: 'seq') items size
		equals: 2
]

{ #category : 'tests' }
KSYamlReaderTest >> testTabAsIndentationIsRefused [

	self assert: ('a:|<t>b: c' copyReplaceAll: '|' with: String cr) expandMacros failsAt: 2 column: 1
]

{ #category : 'running' }
KSYamlReaderTest >> textAt: aName in: aString [

	^ ((KSYamlReader read: aString) at: aName) text
]
