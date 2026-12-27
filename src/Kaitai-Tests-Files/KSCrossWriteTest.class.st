"
I exchange seeded constructions and edits with the official Python writer, including invalid twins.

	KSCrossWriteTest suite run
"
Class {
	#name : 'KSCrossWriteTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests-Files',
	#package : 'Kaitai-Tests-Files'
}

{ #category : 'running' }
KSCrossWriteTest >> compare: record with: tree [

	self assertCollection: record ksFieldNames hasSameElements: tree keys.
	tree keysAndValuesDo: [ :key :expected |
			expected isDictionary
				ifTrue: [ self compare: (record at: key) with: expected ]
				ifFalse: [ self assert: (record at: key) equals: expected ] ]
]

{ #category : 'accessing' }
KSCrossWriteTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'running' }
KSCrossWriteTest >> directory [

	^ KSReferences directory / 'writer' / 'cross'
]

{ #category : 'running' }
KSCrossWriteTest >> exchange: mode [

	| types lines |
	types := Dictionary new.
	lines := (self directory / 'inputs.jsonl') contents lines.
	self assert: lines size equals: 5000.
	(self directory / (mode , '.hex'))
		ensureDelete;
		writeStreamDo: [ :out |
				lines withIndexDo: [ :line :index |
							| row type |
							row := STONJSON fromString: line.
							type := types at: row first ifAbsentPut: [ self type: row first mode: mode ].
							[
								out
									<< (self output: row type: type) hex;
									lf ]
								on: Error , TestFailure
								do: [ :e |
										self fail: ('case {1} {2}' format: {
													 (index - 1).
													 e description }) ] ] ].
	self assert: types size equals: 32
]

{ #category : 'running' }
KSCrossWriteTest >> output: row type: type [

	| parsed record bytes expected |
	parsed := type newStruct
		          ksReadFrom: (KSStream on: (ByteArray readHexFrom: row third readStream));
		          yourself.
	self compare: parsed with: row fourth.
	expected := row fifth.
	record := row second
		          ifTrue: [
				          (parsed at: 'body') at: 'number' put: ((expected at: 'body') at: 'number').
				          parsed ]
		          ifFalse: [
				          | input |
				          input := expected copy.
				          input
					          removeKey: 'total';
					          at: 'body' put: ((expected at: 'body') copy
							           removeKey: 'next_length';
							           yourself).
				          type newStruct ksBuild: input arguments: #(  ) ].
	self compare: record with: expected.
	bytes := record ksBytes.
	(record at: 'body') at: 'number' put: row last.
	self
		should: [ record ksBytes ]
		raise: KSConsistencyError
		withExceptionDo: [ :error | self assert: error path equals: 'body.number' ].
	^ bytes
]

{ #category : 'running' }
KSCrossWriteTest >> packageName [

	^ 'Kaitai-Scratch-Cross'
]

{ #category : 'running' }
KSCrossWriteTest >> tearDown [

	self packageOrganizer packageNamed: self packageName ifPresent: [ :package | package removeFromSystem ].
	super tearDown
]

{ #category : 'running' }
KSCrossWriteTest >> testGenerated [

	self exchange: 'generated'
]

{ #category : 'running' }
KSCrossWriteTest >> testInterpreted [

	self exchange: 'interpreted'
]

{ #category : 'running' }
KSCrossWriteTest >> type: index mode: mode [

	| d |
	d := KSDescription fromFile: self directory / ('cross_{1}.ksy' format: { index }).
	mode = 'generated' ifFalse: [ ^ d type ].
	^ KSClassGenerator new
		  packageName: self packageName;
		  prefix: 'KSCross';
		  generate: d
]
