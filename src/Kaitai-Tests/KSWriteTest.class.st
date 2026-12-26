"
I exercise checks and binary output. Run me with KSWriteTest suite run.
"
Class {
	#name : 'KSWriteTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'tests' }
KSWriteTest >> both: block [

	| d class |
	d := self sample.
	class := KSClassGenerator new
		         packageName: 'Kaitai-Scratch-Writing';
		         prefix: 'KSWriting';
		         generate: d.
	[
		block value: (d build: self values) value: (d readBytes: #[ 1 2 99 ]).
		block value: (class ksBuild: self values) value: (class fromBytes: #[ 1 2 99 ]) ] ensure: [ class package removeFromSystem ]
]

{ #category : 'tests' }
KSWriteTest >> sample [

	^ KSDescription fromString: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: items, type: "part(n)", repeat: expr, repeat-expr: n}
types:
 part:
  params:
   - {id: number, type: u1}
  seq:
   - {id: x, type: u1}
instances:
 total:
  value: items[0].x + n'
]

{ #category : 'tests' }
KSWriteTest >> testBitOrderAndGaps [

	| record |
	record := (KSDescription fromString: 'meta: {id: flags}
seq:
 - {id: a, type: b3le}
 - {id: b, type: u1}
 - {id: c, type: b3be}') readBytes: #[ 248 0 31 44 ].
	record
		at: 'a' put: 5;
		at: 'c' put: 6.
	self assert: record ksBytes equals: #[ 253 0 223 44 ]
]

{ #category : 'tests' }
KSWriteTest >> testBothWriters [

	self both: [ :fresh :parsed |
			self assert: fresh ksBytes equals: #[ 1 2 ].
			(parsed valueAt: 'items[0]') at: 'x' put: 9.
			self assert: parsed ksBytes equals: #[ 1 9 99 ].
			(parsed valueAt: 'items[0]') at: 'x' put: 256.
			self should: [ parsed ksCheck ] raise: KSConsistencyError withExceptionDo: [ :e |
					self assert: e path equals: 'items[0].x'.
					self assert: e location equals: 'pack/types/part/seq/0' ] ]
]

{ #category : 'tests' }
KSWriteTest >> testChangedCount [

	self both: [ :fresh :parsed |
			fresh at: 'n' put: 2.
			self should: [ fresh ksBytes ] raise: KSConsistencyError.
			parsed at: 'items' put: #(  ).
			self should: [ parsed ksBytes ] raise: KSConsistencyError ]
]

{ #category : 'tests' }
KSWriteTest >> testClearInactiveInstance [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
instances:
 b: {pos: 1, type: u1, if: a == 1, valid: 2}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 2 ]).
				r
					at: 'b' put: 2;
					at: 'a' put: 0;
					at: 'b' put: nil.
				self assert: r ksBytes equals: #[ 0 2 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testCompressedRest [

	self
		using: 'meta: {id: pack}
seq:
 - {id: data, size-eos: true, process: zlib, type: part}
types:
 part:
  seq:
   - {id: text, size-eos: true}'
		do: [ :r |
				| original |
				original := KSProcess inverse: (ByteArray new: 100) name: 'zlib' arguments: #(  ).
				r ksReadFrom: (KSStream on: original).
				self assert: r ksBytes equals: original ]
]

{ #category : 'tests' }
KSWriteTest >> testComputedSizeOfDeferredChild [

	self
		using: 'meta: {id: pack}
seq:
 - {id: body, size: total, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}
instances:
 total: {value: _io.size}'
		do: [ :r |
				r ksBuild: (Dictionary newFrom: { ('body' -> (Dictionary newFrom: { ('x' -> 7) })) }) arguments: #(  ).
				self assert: (r ksBytesOfSize: 1) equals: #[ 7 ].
				self assert: (r at: 'total') equals: 0 ]
]

{ #category : 'tests' }
KSWriteTest >> testConflict [

	| record |
	record := (KSDescription fromString: 'meta: {id: overlap}
seq:
 - {id: data, type: u2be}
instances:
 lo: {pos: 1, type: u1}') readBytes: #[ 4 5 ].
	record at: 'lo' put: 5.
	self assert: record ksBytes equals: #[ 4 5 ].
	record at: 'lo' put: 9.
	self should: [ record ksBytes ] raise: KSConsistencyError withExceptionDo: [ :e |
			self assert: e path equals: 'lo'.
			self assert: (e reason includesSubstring: 'conflicting') ]
]

{ #category : 'tests' }
KSWriteTest >> testContract [

	| contract |
	contract := (KSDescription fromString: 'meta:
  id: sample
seq:
  - contents: ABC
  - id: data
    size: 2
    process: custom
instances:
  total:
    value: 2') writeContract.
	self assert: (contract fields at: 'sample/seq/0') equals: '_unnamed0 (fixed contents)'.
	self assert: (contract fields at: 'sample/instances/total') equals: 'computed, read only'.
	self assert: (contract limitations at: 'sample/seq/1') equals: 'no inverse for custom'
]

{ #category : 'tests' }
KSWriteTest >> testDisabledInstance [

	| record |
	record := (KSDescription fromString: 'meta: {id: places}
instances:
 sample: {pos: 0, type: u1}') readBytes: #[ 7 ].
	self assert: (record at: 'sample') equals: 7.
	record at: 'sample' put: 9.
	self assert: record ksBytes equals: #[ 9 ].
	record ksDisable: 'sample'.
	self assert: (record at: 'sample') isNil.
	self assert: record ksBytes equals: #[ 7 ]
]

{ #category : 'tests' }
KSWriteTest >> testEarlierProcessedStream [

	| description record |
	description := KSDescription fromString: 'meta: {id: framed}
seq:
 - {id: data, type: part, size: 3, process: xor(255)}
types:
 part:
  seq:
   - {id: code, type: u1}
instances:
 last:
  io: data._io
  pos: 2
  type: u1'.
	record := description readBytes: #[ 254 91 252 ].
	self assert: (record at: 'last') equals: 3.
	record at: 'last' put: 5.
	self assert: record ksBytes equals: #[ 254 91 250 ]
]

{ #category : 'tests' }
KSWriteTest >> testEdit [

	self both: [ :fresh :parsed |
			| copy |
			copy := parsed ksEditCopy.
			{
				copy.
				fresh } do: [ :each |
					| part |
					part := each valueAt: 'items[0]'.
					self assert: part ksRoot identicalTo: each.
					self assert: part ksParent identicalTo: each.
					self assert: part ksParameters equals: #( 1 ).
					self assert: (each at: 'total') equals: 3.
					part at: 'x' put: 5.
					self assert: (each at: 'total') equals: 6.
					self should: [ each at: 'total' put: 7 ] raise: KSConsistencyError ].
			self assert: (parsed at: 'total') equals: 3 ]
]

{ #category : 'tests' }
KSWriteTest >> testEmptyUnterminatedField [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: data, terminator: 0, eos-error: false}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 7 ]).
				r at: 'a' put: 8.
				self assert: r ksBytes equals: #[ 8 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testExplicitSize [

	| record |
	record := (KSDescription fromString: 'meta: {id: sized}
seq:
 - {id: code, type: u1}
 - {id: rest, size: _io.size - _io.pos}') build: (Dictionary newFrom: {
				           ('code' -> 7).
				           ('rest' -> #[ 8 9 ]) }).
	self assert: (record ksBytesOfSize: 3) equals: #[ 7 8 9 ].
	self assert: record ksStream atEnd
]

{ #category : 'tests' }
KSWriteTest >> testFailedRename [

	| file record |
	file := FileSystem memory root / 'original'.
	file binaryWriteStreamDo: [ :out | out nextPutAll: #[ 77 ] ].
	record := self sample build: self values.
	self should: [ record ksWriteFile: file ] raise: KSDestinationError.
	self assert: (file binaryReadStreamDo: [ :s | s upToEnd ]) equals: #[ 77 ].
	self assert: file parent children size equals: 1
]

{ #category : 'tests' }
KSWriteTest >> testFile [

	| file record |
	file := FileLocator temp / UUID new asString.
	record := self sample build: self values.
	[
		file binaryWriteStreamDo: [ :s | s nextPutAll: #[ 99 ] ].
		record ksWriteFile: file.
		self assert: (file binaryReadStreamDo: [ :s | s upToEnd ]) equals: #[ 1 2 ].
		record at: 'n' put: 0.
		self should: [ record ksWriteFile: file ] raise: KSConsistencyError.
		self assert: (file binaryReadStreamDo: [ :s | s upToEnd ]) equals: #[ 1 2 ] ] ensure: [ file ensureDelete ]
]

{ #category : 'tests' }
KSWriteTest >> testGeneratedContract [

	self both: [ :fresh :parsed |
			fresh ksIsFresh ifTrue: [
					(fresh isKindOf: KSGeneratedStruct) ifTrue: [
						self assert: fresh class ksWriteContract fields equals: self sample writeContract fields ] ] ]
]

{ #category : 'tests' }
KSWriteTest >> testInvalidatedChild [

	| description class |
	description := KSDescription fromString: 'meta: {id: places}
seq:
 - {id: offset, type: u1}
instances:
 sample: {pos: offset, type: part}
types:
 part:
  seq:
   - {id: number, type: u1}'.
	class := KSClassGenerator new
		         packageName: 'Kaitai-Scratch-Writing';
		         prefix: 'KSWriting';
		         generate: description.
	[
		{
			(description readBytes: #[ 1 4 5 ]).
			(class fromBytes: #[ 1 4 5 ]) } do: [ :record |
				| child |
				child := record at: 'sample'.
				record at: 'offset' put: 2.
				self should: [ child at: 'number' put: 9 ] raise: KSConsistencyError withExceptionDo: [ :e |
					self assert: e path equals: 'sample'.
					self assert: e location equals: 'places/instances/sample' ].
				(record at: 'sample') at: 'number' put: 9.
				self assert: record ksBytes equals: #[ 2 4 9 ] ] ] ensure: [ class package removeFromSystem ]
]

{ #category : 'tests' }
KSWriteTest >> testInverse [

	| record |
	record := (KSDescription fromString: 'meta: {id: packet}
seq:
 - {id: msg, type: payload, size: 3, process: xor(255)}
types:
 payload:
  seq:
   - {id: text, type: str, encoding: UTF-8, size-eos: true}') readBytes: #[ 158 157 156 ].
	(record at: 'msg') at: 'text' put: 'xyz'.
	self assert: record ksBytes equals: #[ 135 134 133 ]
]

{ #category : 'tests' }
KSWriteTest >> testKeepAbsentTerminator [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: data, terminator: 0, eos-error: false}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 7 65 66 ]).
				r at: 'a' put: 8.
				self assert: r ksBytes equals: #[ 8 65 66 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testLateWriteToRest [

	self
		using: 'meta: {id: pack}
seq:
 - {id: data, size-eos: true, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}
instances:
 last: {io: data._io, pos: 2, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 43 ]).
				r at: 'last' put: 9.
				self assert: r ksBytes equals: #[ 1 42 9 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testLimits [

	| record |
	record := (KSDescription fromString: 'meta: {id: enormous}
instances:
 end: {pos: 1000000000, type: u1}') build: (Dictionary newFrom: { ('end' -> 1) }).
	self should: [ record ksCheck ] raise: KSConsistencyError
]

{ #category : 'tests' }
KSWriteTest >> testMissingInverse [

	| record |
	record := (KSDescription fromString: 'meta: {id: transformed}
seq:
 - {id: msg, size: 2, process: missing}') build: (Dictionary newFrom: { ('msg' -> #[ 1 2 ]) }).
	self
		should: [ record ksBytes ]
		raise: KSConsistencyError
		withExceptionDo: [ :e | self assert: (e reason includesSubstring: 'no inverse') ]
]

{ #category : 'tests' }
KSWriteTest >> testNonzeroStart [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}'
		do: [ :r |
				r ksReadFrom: ((KSStream on: #[ 91 7 92 ])
						 position: 1;
						 yourself).
				self assert: (r ksEditCopy at: 'a') equals: 7.
				r at: 'a' put: 8.
				self assert: r ksBytes equals: #[ 91 8 92 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testPreview [

	| record text out |
	record := self sample readBytes: #[ 1 2 3 ].
	(record valueAt: 'items[0]') at: 'x' put: 5.
	text := KSWritePreview new textFor: record.
	self assert: (text includesSubstring: 'items[0].x').
	self assert: (text includesSubstring: (String tab join: #( '1' '02' '05' ))).
	out := ByteArray new writeStream.
	self assert: (record ksWriteOn: out) equals: 3.
	self assert: out contents equals: #[ 1 5 3 ]
]

{ #category : 'tests' }
KSWriteTest >> testPreviewBitFields [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: b3}
 - {id: b, type: b5}'
		do: [ :r |
				| lines |
				r ksReadFrom: (KSStream on: #[ 1 ]).
				r at: 'a' put: 1.
				lines := (KSWritePreview new textFor: r) lines.
				self assert: (lines includes: 'a').
				self deny: (lines includes: 'b') ]
]

{ #category : 'tests' }
KSWriteTest >> testProcessedReplacementKeepsGaps [

	self
		using: 'meta: {id: pack}
seq:
 - {id: body, size: 2, process: xor(255), type: part}
types:
 part:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 213 100 ]).
				r at: 'body' put: (Dictionary newFrom: { ('x' -> 1) }).
				self assert: r ksBytes equals: #[ 254 100 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testRepeatedConstants [

	self
		using: 'meta: {id: pack}
seq:
 - {id: header, contents: ABC, repeat: expr, repeat-expr: 2}'
		do: [ :r |
				r ksBuild: Dictionary new arguments: #(  ).
				self assert: r ksBytes equals: 'ABCABC' asByteArray ]
]

{ #category : 'tests' }
KSWriteTest >> testReplacementKeepsGaps [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: body, size: 2, type: "part(n)"}
types:
 part:
  params:
   - {id: n, type: u1}
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 100 ]).
				r
					at: 'n' put: 2;
					at: 'body' put: (Dictionary newFrom: { ('x' -> 42) }).
				self assert: r ksBytes equals: #[ 2 42 100 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testRetryAfterWrongSize [

	self
		using: 'meta: {id: pack}
seq:
 - {id: data, size: total}
instances:
 total: {value: _io.size}'
		do: [ :r |
				r ksBuild: (Dictionary newFrom: { ('data' -> #[ 1 2 ]) }) arguments: #(  ).
				self assert: (r at: 'total') equals: 0.
				self should: [ r ksBytesOfSize: 1 ] raise: KSConsistencyError.
				self assert: (r ksBytesOfSize: 2) equals: #[ 1 2 ].
				self assert: (r at: 'total') equals: 0 ]
]

{ #category : 'tests' }
KSWriteTest >> testShortDestination [

	| stream record |
	stream := KSShortDestination new.
	record := self sample build: self values.
	self should: [ record ksWriteOn: stream ] raise: KSDestinationError.
	self assert: stream position equals: 1.
	record at: 'n' put: 5.
	self should: [ record ksWriteOn: stream ] raise: KSConsistencyError
]

{ #category : 'tests' }
KSWriteTest >> testSwitchAndParameterChanges [

	| record description |
	description := KSDescription fromString: 'meta: {id: switcher}
seq:
 - {id: kind, type: u1}
 - {id: n, type: u1}
 - id: payload
   type:
    switch-on: kind
    cases:
     1: part(n)
     2: other
types:
 part:
  params:
   - {id: size, type: u1}
  seq:
   - {id: data, size: size}
 other:
  seq:
   - {id: data, type: u1}'.
	record := description readBytes: #[ 1 1 4 ].
	record at: 'n' put: 2.
	self should: [ record ksBytes ] raise: KSConsistencyError.
	record at: 'kind' put: 2.
	self should: [ record ksBytes ] raise: KSConsistencyError.
	record at: 'payload' put: (Dictionary newFrom: { ('data' -> 9) }).
	self assert: record ksBytes equals: #[ 2 2 9 ]
]

{ #category : 'tests' }
KSWriteTest >> testUnknownNestedKey [

	self
		using: 'meta: {id: pack}
seq:
 - {id: items, type: part, repeat: expr, repeat-expr: 1}
types:
 part:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				self
					should: [ r ksBuild: (Dictionary newFrom: { ('items' -> { (Dictionary newFrom: { ('no_such' -> 1) }) }) }) arguments: #(  ) ]
					raise: KSConsistencyError
					withExceptionDo: [ :e |
							self assert: e path equals: 'items[0].no_such'.
							self assert: e location equals: 'pack/seq/0' ] ]
]

{ #category : 'tests' }
KSWriteTest >> testValidateAfterWrite [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: b, type: u1, valid: {expr: _io.pos == 2}}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 2 ]).
				self assert: r ksBytes equals: #[ 1 2 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testValidateLazyView [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
instances:
 b: {pos: 0, type: u1, valid: 1}'
		do: [ :r |
				| file |
				r ksReadFrom: (KSStream on: #[ 1 ]).
				self assert: (r at: 'b') equals: 1.
				r at: 'a' put: 2.
				file := FileSystem memory root / 'out'.
				self should: [ r ksWriteFile: file ] raise: KSConsistencyError withExceptionDo: [ :e | self assert: e path equals: 'b' ].
				self deny: file exists ]
]

{ #category : 'tests' }
KSWriteTest >> using: source do: block [

	| description class |
	description := KSDescription fromString: source.
	class := KSClassGenerator new
		         packageName: 'Kaitai-Scratch-Writing';
		         prefix: 'KSWriting';
		         generate: description.
	[
		{
			description type.
			class } do: [ :type | block value: type newStruct ] ] ensure: [ class package removeFromSystem ]
]

{ #category : 'tests' }
KSWriteTest >> values [

	^ Dictionary newFrom: {
			  ('n' -> 1).
			  ('items' -> { (Dictionary newFrom: { ('x' -> 2) }) }) }
]
