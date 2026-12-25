"
I read small pieces of data with small descriptions. My subclasses do it with the interpreter and with generated classes, which must answer the same, errors included.
"
Class {
	#name : 'KSReadingTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'testing' }
KSReadingTest class >> isAbstract [

	^ self == KSReadingTest
]

{ #category : 'testing' }
KSReadingTest class >> shouldInheritSelectors [

	^ true
]

{ #category : 'running' }
KSReadingTest >> failureOf: aBlock [
	"Answer the error that a read ends in."

	^ [
		  aBlock value.
		  self fail: 'The read should fail.' ]
		  on: KSReadError
		  do: [ :error | error ]
]

{ #category : 'running' }
KSReadingTest >> header: aString [
	"Answer a description: the text of its fields behind a `meta`."

	^ 'meta:
  id: sample
  endian: be
' , aString
]

{ #category : 'running' }
KSReadingTest >> read: aStream of: aDescription [

	^ self subclassResponsibility
]

{ #category : 'running' }
KSReadingTest >> read: aByteArray with: aString [
	"Read bytes with a description given as text."

	^ self read: (KSStream on: aByteArray) of: (KSDescription fromString: aString)
]

{ #category : 'tests - numbers' }
KSReadingTest >> testBitsInBothOrders [

	| struct |
	struct := self read: #[ 2r10110001 2r10110001 ] with: (self header: 'seq:
  - {id: a, type: b3be}
  - {id: b, type: b1be}
  - {id: rest, type: b4be}
  - {id: c, type: b3le}
').
	self assert: (struct valueAt: 'a') equals: 2r101.
	self assert: (struct valueAt: 'b').
	self assert: (struct valueAt: 'rest') equals: 1.
	self assert: (struct valueAt: 'c') equals: 2r001
]

{ #category : 'tests - bytes' }
KSReadingTest >> testBytesTooShort [

	| error |
	error := self failureOf: [
			         self read: #[ 9 1 2 ] with: (self header: 'seq:
  - {id: len, type: u1}
  - {id: body, type: body}
types:
  body:
    seq:
      - {id: data, size: _root.len}
') ].
	self assert: error class equals: KSEndOfStreamError.
	self assert: error path equals: 'body.data'.
	self assert: error offset equals: 1
]

{ #category : 'tests - limits' }
KSReadingTest >> testComputedFieldThatNeedsItself [

	| struct |
	struct := self read: #[  ] with: (self header: 'instances:
  a: {pos: b, type: u1}
  b: {pos: a, type: u1}
').
	self should: [ struct valueAt: 'a' ] raise: KSLimitError
]

{ #category : 'tests - failures' }
KSReadingTest >> testDivisionByZero [

	| struct error |
	struct := self read: #[ 0 ] with: (self header: 'seq:
  - {id: n, type: u1}
instances:
  part:
    value: 10 / n
').
	error := self failureOf: [ struct valueAt: 'part' ].
	self assert: error class equals: KSEvaluationError.
	self assert: error path equals: 'part'
]

{ #category : 'tests' }
KSReadingTest >> testDivisionThatMayHaveAFloat [
	"The type of the division is known before the data is read, so it cannot depend on the data."

	| description |
	description := self header: 'seq:
  - {id: kind, type: u1}
instances:
  half: {value: ''(kind == 0 ? 3 : 1.5) / 2''}
'.
	self assert: ((self read: #[ 0 ] with: description) at: 'half') equals: 1.5.
	self assert: ((self read: #[ 1 ] with: description) at: 'half') equals: 0.75
]

{ #category : 'tests - limits' }
KSReadingTest >> testEndlessRecursionIsStopped [

	self
		should: [
				self read: #[ 1 ] with: (self header: 'seq:
  - {id: node, type: node}
types:
  node:
    seq:
      - {id: node, type: node}
') ]
		raise: KSLimitError
]

{ #category : 'tests - limits' }
KSReadingTest >> testEndlessRepetitionIsStopped [

	| stream |
	stream := KSStream on: #[ 1 ] session: (KSReadSession new
			           maximumEmptyElements: 100;
			           yourself).
	self
		should: [
				self read: stream of: (KSDescription fromString: (self header: 'seq:
  - {id: items, size: 0, repeat: until, repeat-until: ''false''}
')) ]
		raise: KSLimitError
]

{ #category : 'tests - failures' }
KSReadingTest >> testFailureKeepsWhatWasRead [

	| error |
	error := self failureOf: [
			         self read: #[ 7 1 2 3 ] with: (self header: 'seq:
  - {id: head, type: u1}
  - {id: items, type: u2, repeat: expr, repeat-expr: 2}
') ].
	self assert: error path equals: 'items[1]'.
	self assert: error offset equals: 3.
	self assert: (error topStruct valueAt: 'head') equals: 7
]

{ #category : 'tests' }
KSReadingTest >> testFieldNamedFields [
	"The name must not clash with a method of the runtime."

	| struct |
	struct := self read: #[ 1 2 3 ] with: (self header: 'seq:
  - {id: fields, type: u1}
  - {id: stream, type: u1}
  - {id: class, type: u1}
').
	self assert: (#( 'fields' 'stream' 'class' ) collect: [ :each | struct at: each ]) equals: #( 1 2 3 )
]

{ #category : 'tests - numbers' }
KSReadingTest >> testFloatsInBothOrders [

	| struct |
	struct := self read: #[ 16r3F 16rC0 0 0 0 0 0 0 0 0 16r04 16rC0 ] with: (self header: 'seq:
  - {id: a, type: f4}
  - {id: b, type: f8le}
').
	self assert: (struct valueAt: 'a') equals: 1.5.
	self assert: (struct valueAt: 'b') equals: -2.5
]

{ #category : 'tests - numbers' }
KSReadingTest >> testIntegersInBothOrders [

	| struct |
	struct := self read: #[ 1 2 1 2 255 254 254 255 ] with: (self header: 'seq:
  - {id: a, type: u2}
  - {id: b, type: u2le}
  - {id: c, type: s2be}
  - {id: d, type: s2le}
').
	self assert: (struct valueAt: 'a') equals: 16r0102.
	self assert: (struct valueAt: 'b') equals: 16r0201.
	self assert: (struct valueAt: 'c') equals: -2.
	self assert: (struct valueAt: 'd') equals: -2
]

{ #category : 'tests - structures' }
KSReadingTest >> testLazyInstanceAtAPlace [
	"An instance is read when it is asked for, and leaves the stream where it was."

	| struct |
	struct := self read: #[ 9 1 2 ] with: (self header: 'seq:
  - {id: place, type: u1}
  - {id: next, type: u1}
instances:
  far: {pos: place, type: u1}
  near: {pos: 2, type: u1}
').
	self assert: (struct valueAt: 'next') equals: 1.
	self assert: (struct valueAt: 'near') equals: 2.
	self assert: struct ksStream position equals: 2.
	self assert: (self failureOf: [ struct valueAt: 'far' ]) path equals: 'far'
]

{ #category : 'tests' }
KSReadingTest >> testMemberNamedOn [
	"YAML 1.1 reads `on` and `off` as booleans, and so does the official compiler."

	| struct |
	struct := self read: #[ 1 ] with: (self header: 'seq:
  - {id: state, type: u1, enum: state}
enums:
  state: {0: off, 1: on}
').
	self assert: (struct at: 'state') name equals: 'true'
]

{ #category : 'tests - bytes' }
KSReadingTest >> testPaddingIsStripped [

	| struct |
	struct := self read: #[ 65 66 32 32 67 0 90 32 ] with: (self header: 'seq:
  - {id: a, type: str, size: 4, pad-right: 0x20, encoding: ASCII}
  - {id: b, size: 4, terminator: 0, pad-right: 0x20}
').
	self assert: (struct valueAt: 'a') equals: 'AB'.
	self assert: (struct valueAt: 'b') equals: #[ 67 ]
]

{ #category : 'tests - structures' }
KSReadingTest >> testParameters [

	| struct |
	struct := self read: #[ 1 2 3 ] with: (self header: 'seq:
  - {id: part, type: ''part(2, "x")''}
types:
  part:
    params:
      - {id: count, type: u1}
      - {id: label, type: str}
    seq:
      - {id: items, type: u1, repeat: expr, repeat-expr: count}
').
	self assert: (struct valueAt: 'part.items') equals: #( 1 2 ).
	self assert: (struct valueAt: 'part.label') equals: 'x'
]

{ #category : 'tests - structures' }
KSReadingTest >> testParentAndRoot [

	| struct |
	struct := self read: #[ 3 4 ] with: (self header: 'seq:
  - {id: a, type: u1}
  - {id: mid, type: mid}
types:
  mid:
    seq:
      - {id: b, type: u1}
      - {id: leaf, type: leaf}
  leaf:
    instances:
      sum: {value: _parent.b * 10 + _root.a}
').
	self assert: (struct valueAt: 'mid.leaf.sum') equals: 43.
	self assert: (struct valueAt: 'mid') ksParent identicalTo: struct.
	self assert: (struct valueAt: 'mid.leaf') ksRoot identicalTo: struct
]

{ #category : 'tests - repetitions' }
KSReadingTest >> testRepeatUntil [

	| struct |
	struct := self read: #[ 1 2 0 9 ] with: (self header: 'seq:
  - {id: items, type: u1, repeat: until, repeat-until: _ == 0}
  - {id: rest, type: u1, repeat: eos}
').
	self assert: (struct valueAt: 'items') equals: #( 1 2 0 ).
	self assert: (struct valueAt: 'rest') equals: #( 9 )
]

{ #category : 'tests' }
KSReadingTest >> testStructureIsSeenWhileItIsRead [

	| struct |
	struct := self read: #[ 2 8 9 ] with: (self header: 'seq:
  - {id: tag, type: tag}
types:
  tag:
    seq:
      - {id: len, type: u1}
      - {id: body, type: body}
  body:
    seq:
      - {id: data, size: _root.tag.len}
').
	self assert: (struct valueAt: 'tag.body.data') equals: #[ 8 9 ]
]

{ #category : 'tests' }
KSReadingTest >> testStructureWithoutItsBytesIsNotKept [

	| error |
	error := self failureOf: [
			         self read: #[ 7 1 ] with: (self header: 'seq:
  - {id: head, type: u1}
  - {id: body, type: body, size: 5}
types:
  body:
    seq:
      - {id: data, type: u1}
') ].
	self assert: error path equals: 'body'.
	self assert: (error topStruct valueAt: 'head') equals: 7.
	self assert: (error topStruct at: 'body') isNil
]

{ #category : 'tests - structures' }
KSReadingTest >> testSubstreamEndsTheRead [

	| error |
	error := self failureOf: [
			         self read: #[ 1 2 3 4 5 ] with: (self header: 'seq:
  - {id: box, type: box, size: 2}
types:
  box:
    seq:
      - {id: n, type: u4}
') ].
	self assert: error class equals: KSEndOfStreamError.
	self assert: error path equals: 'box.n'.
	self assert: error offset equals: 0
]

{ #category : 'tests - structures' }
KSReadingTest >> testSwitch [
	"A number that is no member of the enumeration stays a number, and matches no case."

	| struct |
	struct := self read: #[ 1 0 5 2 7 3 ] with: (self header: 'seq:
  - {id: items, type: item, repeat: eos}
types:
  item:
    seq:
      - {id: kind, type: u1, enum: kind}
      - id: body
        type:
          switch-on: kind
          cases:
            kind::wide: u2
            kind::narrow: u1
enums:
  kind: {1: wide, 2: narrow}
').
	self assert: ((struct valueAt: 'items') collect: [ :each | each valueAt: 'body' ]) equals: #( 5 7 nil ).
	self assert: (struct valueAt: 'items[0].kind') name equals: 'wide'.
	self assert: (struct valueAt: 'items[2].kind') equals: 3
]

{ #category : 'tests - bytes' }
KSReadingTest >> testTerminatorIsConsumed [

	| struct |
	struct := self read: #[ 65 66 0 67 0 68 ] with: (self header: 'seq:
  - {id: a, type: strz, encoding: ASCII}
  - {id: b, terminator: 0, consume: false}
  - {id: c, terminator: 0, include: true}
  - {id: d, size-eos: true}
').
	self assert: (struct valueAt: 'a') equals: 'AB'.
	self assert: (struct valueAt: 'b') equals: #[ 67 ].
	self assert: (struct valueAt: 'c') equals: #[ 0 ].
	self assert: (struct valueAt: 'd') equals: #[ 68 ]
]

{ #category : 'tests - structures' }
KSReadingTest >> testTitle [

	| struct |
	struct := self read: #[ 65 ] with: (self header: 'seq:
  - {id: name, type: str, size: 1, encoding: ASCII}
-webide-representation: ''{name}''
to-string: ''"file " + name''
').
	self assert: struct ksTitle equals: 'file A'
]

{ #category : 'tests - limits' }
KSReadingTest >> testUnpackedDataIsCounted [

	| packed stream |
	packed := ByteArray streamContents: [ :out |
			          (ZLibWriteStream on: out)
				          nextPutAll: (ByteArray new: 100000);
				          close ].
	stream := KSStream on: packed session: (KSReadSession new
			           maximumUnpackedSize: 1000;
			           yourself).
	self
		should: [
				self read: stream of: (KSDescription fromString: (self header: 'seq:
  - {id: data, size-eos: true, process: zlib}
')) ]
		raise: KSLimitError
]

{ #category : 'tests - failures' }
KSReadingTest >> testValidation [

	| source error |
	source := self header: 'seq:
  - {id: version, type: u1, valid: {min: 1, max: 3}}
'.
	self assert: ((self read: #[ 3 ] with: source) valueAt: 'version') equals: 3.
	error := self failureOf: [ self read: #[ 4 ] with: source ].
	self assert: error class equals: KSValidationGreaterThanError.
	self assert: error path equals: 'version'
]
