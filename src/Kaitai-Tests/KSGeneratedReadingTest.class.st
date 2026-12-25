"
I run the tests of KSReadingTest in one of the two ways to read.
"
Class {
	#name : 'KSGeneratedReadingTest',
	#superclass : 'KSReadingTest',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'accessing' }
KSGeneratedReadingTest >> packageName [

	^ 'Kaitai-Scratch-Reading'
]

{ #category : 'running' }
KSGeneratedReadingTest >> read: aStream of: aDescription [

	^ (KSClassGenerator new
		   packageName: self packageName;
		   prefix: 'KSScratch';
		   generate: aDescription) fromStream: aStream
]

{ #category : 'running' }
KSGeneratedReadingTest >> tearDown [

	self packageOrganizer packageNamed: self packageName ifPresent: [ :package | package removeFromSystem ].
	super tearDown
]

{ #category : 'tests' }
KSGeneratedReadingTest >> testAccessors [

	| struct |
	struct := self read: #[ 1 2 3 ] with: (self header: 'seq:
  - {id: len_data, type: u1}
  - {id: class, type: u1}
instances:
  size: {value: len_data * 2}
').
	self assert: struct lenData equals: 1.
	self assert: struct classField equals: 2.
	self assert: struct sizeField equals: 2
]
