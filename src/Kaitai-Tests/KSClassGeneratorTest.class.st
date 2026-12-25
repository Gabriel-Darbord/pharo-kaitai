"
I am the test of the class whose name I start with.
"
Class {
	#name : 'KSClassGeneratorTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'running' }
KSClassGeneratorTest >> generate: aString [

	^ KSClassGenerator new
		  packageName: self packageName;
		  prefix: 'KSScratch';
		  generate: (KSDescription fromString: aString)
]

{ #category : 'accessing' }
KSClassGeneratorTest >> packageName [

	^ 'Kaitai-Scratch-Generator'
]

{ #category : 'running' }
KSClassGeneratorTest >> tearDown [

	self packageOrganizer packageNamed: self packageName ifPresent: [ :package | package removeFromSystem ].
	super tearDown
]

{ #category : 'tests' }
KSClassGeneratorTest >> testClassNames [

	| class |
	class := self generate: 'meta: {id: my_format}
types:
  head:
    types:
      part_one: {}
'.
	self assert: class name equals: #KSScratchMyFormat.
	self
		assertCollection: (class package definedClasses collect: [ :each | each name ])
		hasSameElements: #( #KSScratchMyFormat #KSScratchMyFormatHead #KSScratchMyFormatHeadPartOne )
]

{ #category : 'tests' }
KSClassGeneratorTest >> testClassesNeedOnlyTheRuntime [
	"A program that ships has the package Kaitai-Runtime, and not the interpreter."

	| allowed |
	self generate: 'meta: {id: a, endian: le}
seq:
  - {id: n, type: u2, valid: {min: 1}}
  - {id: body, size: n, type: part, process: xor(n)}
  - {id: name, type: strz, encoding: UTF-8, if: n > 2}
types:
  part:
    seq:
      - {id: kind, type: u1, enum: kind}
enums:
  kind: {1: one}'.
	allowed := {
		           self packageName.
		           'Kaitai-Runtime'.
		           'Kernel' }.
	(self packageOrganizer packageNamed: self packageName) definedClasses do: [ :class |
			class methods , class class methods do: [ :method |
					method referencedClasses do: [ :each |
						self assert: ((allowed includes: each package name) or: [ each = OrderedCollection ]) description: each name ] ] ]
]

{ #category : 'tests' }
KSClassGeneratorTest >> testDocumentationIsKept [

	| class |
	class := self generate: 'meta: {id: a}
doc: A small format.
seq:
  - {id: x, type: u1, doc: The "x" of it.}'.
	self assert: (class comment includesSubstring: 'A small format.').
	self assert: (class >> #x) comment equals: 'The "x" of it.'
]

{ #category : 'tests' }
KSClassGeneratorTest >> testGeneratingAgainReplacesMethods [
	"Methods of other packages stay, and those whose field is gone go."

	| class |
	class := self generate: 'meta: {id: a}
seq:
  - {id: old, type: u1}'.
	class compile: 'own ^ 42' classified: '*Kaitai-Scratch-Other'.
	self
		assert: (self generate: 'meta: {id: a}
seq:
  - {id: new_field, type: u1}')
		identicalTo: class.
	self assert: (class includesSelector: #newField).
	self deny: (class includesSelector: #old).
	self assert: (class includesSelector: #own).
	self assert: class slotNames asArray equals: #( #newField ).
	self assert: ((class fromBytes: #[ 3 ]) valueAt: 'new_field') equals: 3
]

{ #category : 'tests' }
KSClassGeneratorTest >> testNothingFromTheDescriptionBecomesCode [
	"Texts and comments of the description stand in the source. They must not end there."

	| class struct |
	class := self generate: 'meta: {id: a}
doc: ''" self halt "''
seq:
  - {id: x, type: str, size: 1, encoding: ASCII, doc: ''" . self halt. "''}
instances:
  text:
    value: |
      "'' , self halt , ''"
    doc: "\" ! self halt"
'.
	struct := class fromBytes: #[ 65 ].
	self assert: (struct valueAt: 'text') equals: ''' , self halt , '''.
	class methods do: [ :each | self deny: (each messages includes: #halt) ]
]

{ #category : 'tests' }
KSClassGeneratorTest >> testOtherClassesAreNotReplaced [

	| generator |
	generator := KSClassGenerator new
		             packageName: self packageName;
		             yourself.
	self should: [ generator generate: (KSDescription fromString: 'meta: {id: object}') ] raise: KSError.
	self assert: Object superclass equals: ProtoObject
]
