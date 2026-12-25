"
I run the tests of KSReadingTest in one of the two ways to read.
"
Class {
	#name : 'KSInterpretedReadingTest',
	#superclass : 'KSReadingTest',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'running' }
KSInterpretedReadingTest >> read: aStream of: aDescription [

	^ aDescription readStream: aStream
]

{ #category : 'tests' }
KSInterpretedReadingTest >> testInvalidFieldKeepsItsPlace [

	| error |
	error := self failureOf: [
			         self read: #[ 1 2 3 ] with: (self header: 'seq:
  - {id: head, type: u1}
  - {id: kind, type: u2, valid: 7}
') ].
	self assert: error path equals: 'kind'.
	self assert: (error topStruct ksSpanOf: 'kind') firstByte equals: 1.
	self assert: (error topStruct ksSpanOf: 'kind') lastByte equals: 2
]

{ #category : 'tests' }
KSInterpretedReadingTest >> testSpans [
	"The inspector needs the place of every field."

	| struct span |
	struct := self read: #[ 1 2 3 2r10100000 ] with: (self header: 'seq:
  - {id: head, type: u1}
  - {id: items, type: u1, repeat: expr, repeat-expr: 2}
  - {id: skip, type: b1}
  - {id: bits, type: b2}
').
	self assert: (struct ksSpanOf: 'head') firstByte equals: 0.
	span := struct ksSpanOf: 'items'.
	self assert: span firstByte equals: 1.
	self assert: span lastByte equals: 2.
	self assert: span elements second firstByte equals: 2.
	span := struct ksSpanOf: 'bits'.
	self assert: span start equals: 25.
	self assert: span sizeInBits equals: 2
]
