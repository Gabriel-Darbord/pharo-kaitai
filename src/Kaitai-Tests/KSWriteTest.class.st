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
KSWriteTest >> assert: record preservesFileOnErrorAt: field [

	| file |
	file := FileSystem memory root / 'out'.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: #[ 7 8 9 ] ].
	self
		should: [ record ksWriteFile: file ]
		raise: KSConsistencyError
		withExceptionDo: [ :error | self assert: error path equals: field ].
	self assert: (file binaryReadStreamDo: [ :stream | stream upToEnd ]) equals: #[ 7 8 9 ]
]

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
KSWriteTest >> moveViewIn: bytes do: block [

	self
		using: 'meta: {id: pack}
seq:
 - {id: offset, type: u1}
instances:
 view: {pos: offset, size: 2, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}
  instances:
   extra: {pos: 1, type: u1}'
		do: [ :r |
				| view |
				r ksReadFrom: (KSStream on: bytes).
				view := r at: 'view'.
				view at: 'x' put: 9.
				r at: 'offset' put: 3.
				block value: r value: view ]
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
KSWriteTest >> testActivateTail [

	self
		using: 'meta: {id: pack}
seq:
 - {id: tag, type: u1}
 - {id: data, terminator: 0, eos-error: false}
 - {id: tail, type: u1, if: tag == 1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 0 65 66 ]).
				r
					at: 'tag' put: 1;
					at: 'tail' put: 4.
				self assert: r ksBytes equals: #[ 1 65 66 0 4 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testActivateTailWithConflict [

	self
		using: 'meta: {id: pack}
seq:
 - {id: tag, type: u1}
 - {id: data, terminator: 0, eos-error: false}
 - {id: tail, type: u1, if: tag == 1}
instances:
 check: {pos: 3, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 0 65 66 ]).
				r
					at: 'tag' put: 1;
					at: 'tail' put: 4;
					at: 'check' put: 9.
				self
					should: [ r ksBytes ]
					raise: KSConsistencyError
					withExceptionDo: [ :error | self assert: (error reason includesSubstring: 'conflicting') ] ]
]

{ #category : 'tests' }
KSWriteTest >> testActivateTailWithOverlap [

	self
		using: 'meta: {id: pack}
seq:
 - {id: tag, type: u1}
 - {id: data, terminator: 0, eos-error: false}
 - {id: tail, type: u1, if: tag == 1}
instances:
 check: {pos: 3, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 0 65 66 ]).
				r
					at: 'tag' put: 1;
					at: 'tail' put: 4;
					at: 'check' put: 0.
				self assert: r ksBytes equals: #[ 1 65 66 0 4 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testBig5AndEUCKRFields [

	self
		using: 'meta: {id: labels}
seq:
 - {id: title, type: str, encoding: Big5, size: 2}
 - {id: name, type: strz, encoding: EUC-KR}
instances:
 tail: {pos: 5, type: str, encoding: Big5, size: 2}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 164 164 176 161 0 164 229 ]).
				self assert: (r at: 'title') equals: '中'.
				self assert: (r at: 'name') equals: '가'.
				self assert: (r at: 'tail') equals: '文'.
				r
					at: 'title' put: '文';
					at: 'name' put: '나';
					at: 'tail' put: '一'.
				self assert: r ksBytes equals: #[ 164 229 179 170 0 164 64 ].
				r at: 'title' put: '中文'.
				self should: [ r ksCheck ] raise: KSConsistencyError withExceptionDo: [ :error | self assert: error path equals: 'title' ] ]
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
KSWriteTest >> testBoundedConstants [

	self
		using: 'meta: {id: pack}
seq:
 - {id: parts, type: part, repeat: expr, repeat-expr: 4}
types:
 part:
  seq:
   - {id: data, contents: ABCDEFGHIJKLMNOPQRSTUVWXYZabcdef, repeat: expr, repeat-expr: 1000}'
		do: [ :r |
				r ksBuild: (Dictionary newFrom: { ('parts' -> ((1 to: 4) collect: [ :i | Dictionary new ])) }) arguments: #(  ).
				self assert: ((r at: 'parts') first at: 'data') class equals: KSRepeatedContents.
				self assert: ((r at: 'parts') first at: 'data') size equals: 1000.
				self assert: r ksBytes size equals: 128000 ]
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
KSWriteTest >> testConditionalConstantAppears [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, contents: A, if: _io.size > 0, repeat: expr, repeat-expr: _io.size}'
		do: [ :r |
				r ksBuild: Dictionary new arguments: #(  ).
				self assert: (r ksBytesOfSize: 2) equals: #[ 65 65 ].
				self assert: (r at: 'a') size equals: 2 ]
]

{ #category : 'tests' }
KSWriteTest >> testConditionalConstantDisappears [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, contents: A, if: _io.size == 0, repeat: expr, repeat-expr: 1}
 - {id: b, type: u1}'
		do: [ :r |
				r ksBuild: (Dictionary newFrom: { ('b' -> 9) }) arguments: #(  ).
				self assert: (r ksBytesOfSize: 1) equals: #[ 9 ].
				self assert: (r at: 'a') isNil ]
]

{ #category : 'tests' }
KSWriteTest >> testConditionalConstants [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, contents: A, if: _io.pos == 0}
 - {id: b, contents: B, if: _io.pos == 0}'
		do: [ :r |
				r ksBuild: Dictionary new arguments: #(  ).
				self assert: r ksBytes equals: #[ 65 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testConditionalCountAfterEdit [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: items, contents: ABC, if: n > 0, repeat: expr, repeat-expr: n}'
		do: [ :r |
				r ksBuild: (Dictionary newFrom: { ('n' -> 1) }) arguments: #(  ).
				self assert: (r at: 'items') size equals: 1.
				r at: 'n' put: 0.
				self assert: r ksBytes equals: #[ 0 ].
				self assert: (r at: 'items') isNil.
				r at: 'n' put: 1.
				self assert: (r at: 'items') size equals: 1.
				self assert: r ksBytes equals: #[ 1 65 66 67 ] ]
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
KSWriteTest >> testCountInUnsizedChild [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: part, type: part}
types:
 part:
  seq:
   - {id: items, contents: ABC, repeat: expr, repeat-expr: _io.pos}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('n' -> 2).
								 ('part' -> Dictionary new) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 2 65 66 67 ].
				self assert: (r valueAt: 'part.items') size equals: 1 ]
]

{ #category : 'tests' }
KSWriteTest >> testCountInsideDynamicSize [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: parts, type: part, size: _io.pos + 3}
types:
 part:
  seq:
   - {id: items, contents: A, repeat: expr, repeat-expr: _io.size / 2}
   - {id: body, type: "payload(items.size)"}
 payload:
  params:
   - {id: len, type: u1}
  seq:
   - {id: text, size: len}'
		do: [ :r |
				| part |
				part := [ :bytes | Dictionary newFrom: { ('body' -> (Dictionary newFrom: { ('text' -> bytes) })) } ].
				r
					ksBuild: (Dictionary newFrom: {
								 ('n' -> 7).
								 ('parts' -> (part value: #[ 2 3 ])) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 7 65 65 2 3 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testCountInsideRepetition [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: parts, type: part, repeat: expr, repeat-expr: 2}
types:
 part:
  seq:
   - {id: items, contents: A, repeat: expr, repeat-expr: _io.pos}
   - {id: body, type: "payload(items.size)"}
 payload:
  params:
   - {id: len, type: u1}
  seq:
   - {id: text, size: len}'
		do: [ :r |
				| part |
				part := [ :bytes | Dictionary newFrom: { ('body' -> (Dictionary newFrom: { ('text' -> bytes) })) } ].
				r
					ksBuild: (Dictionary newFrom: {
								 ('n' -> 7).
								 ('parts' -> {
									  (part value: #[ 1 ]).
									  (part value: #[ 2 3 4 ]) }) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 7 65 1 65 65 65 2 3 4 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testCountInsideSizedStream [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: parts, type: part, size: 4}
types:
 part:
  seq:
   - {id: items, contents: A, repeat: expr, repeat-expr: _io.size / 2}
   - {id: body, type: "payload(items.size)"}
 payload:
  params:
   - {id: len, type: u1}
  seq:
   - {id: text, size: len}'
		do: [ :r |
				| part |
				part := [ :bytes | Dictionary newFrom: { ('body' -> (Dictionary newFrom: { ('text' -> bytes) })) } ].
				r
					ksBuild: (Dictionary newFrom: {
								 ('n' -> 7).
								 ('parts' -> (part value: #[ 2 3 ])) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 7 65 65 2 3 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testCyclicViewSameBranch [

	self
		using: 'meta: {id: pack}
seq:
 - {id: ptr, type: u1}
 - {id: start, type: wrapper}
types:
 wrapper:
  seq:
   - {id: flag, type: u1}
  instances:
   node: {pos: 2, type: node}
 node:
  seq:
   - {id: x, type: u1}
  instances:
   link: {pos: 1, type: wrapper, if: _parent.flag == 1}
   data: {pos: _root.ptr, type: u1, if: _parent.flag == 0}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 2 1 7 0 ]).
				self assert: r ksBytes equals: #[ 2 1 7 0 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testDanglingPosition [

	self
		using: 'meta: {id: pack}
seq:
 - {id: offset, type: u1}
instances:
 view: {pos: offset, type: u1}'
		do: [ :r |
				| file |
				r ksReadFrom: (KSStream on: #[ 1 42 ]).
				self assert: (r at: 'view') equals: 42.
				r at: 'offset' put: 2.
				file := FileSystem memory root / 'out'.
				self should: [ r ksWriteFile: file ] raise: KSConsistencyError withExceptionDo: [ :e | self assert: e path equals: 'view' ].
				self deny: file exists ]
]

{ #category : 'tests' }
KSWriteTest >> testDefaultsSurviveFailedWrite [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, contents: A, if: _io.size > 1, repeat: expr, repeat-expr: _io.size - 1}
 - {id: b, type: u1}'
		do: [ :r |
				r ksBuild: (Dictionary newFrom: { ('b' -> 9) }) arguments: #(  ).
				self assert: (r ksBytesOfSize: 3) equals: #[ 65 65 9 ].
				self should: [ r ksBytesOfSize: 0 ] raise: KSConsistencyError.
				self assert: (r at: 'a') size equals: 2.
				self assert: (r ksBytesOfSize: 1) equals: #[ 9 ].
				self assert: (r at: 'a') isNil.
				self assert: (r ksBytesOfSize: 2) equals: #[ 65 9 ].
				self assert: (r at: 'a') size equals: 1 ]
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
KSWriteTest >> testEUCKRSyllableAndBig5Terminator [

	self
		using: 'meta: {id: labels}
seq:
 - {id: title, type: strz, encoding: Big5}
 - {id: name, type: str, encoding: EUC-KR, size: 8}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 164 64 0 164 212 164 161 164 191 164 162 ]).
				self assert: (r at: 'title') equals: '一'.
				self assert: (r at: 'name') equals: '갂'.
				r
					at: 'title' put: 'A十';
					at: 'name' put: '갃'.
				self assert: r ksBytes equals: #[ 65 164 81 0 164 212 164 161 164 191 164 163 ] ]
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
KSWriteTest >> testExplicitInactiveConstant [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, contents: A, if: _io.size == 0}
 - {id: b, type: u1}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('b' -> 9).
								 ('a' -> #[ 65 ]) })
					arguments: #(  ).
				self should: [ r ksBytesOfSize: 1 ] raise: KSConsistencyError.
				self assert: (r at: 'a') equals: #[ 65 ] ]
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
KSWriteTest >> testFailedMoveKeepsVerifiedSource [

	self
		using: 'meta: {id: pack}
seq:
 - {id: offset, type: u1}
instances:
 view: {pos: offset, size: 2, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}
  instances:
   extra: {pos: 1, type: u1, valid: 101}'
		do: [ :r |
				| view |
				r ksReadFrom: (KSStream on: #[ 1 42 100 43 101 ]).
				view := r at: 'view'.
				view at: 'x' put: 9.
				r at: 'offset' put: 3.
				r ksCheck.
				self assert: (view at: 'extra') equals: 101.
				r at: 'offset' put: 1.
				self should: [ r ksCheck ] raise: KSConsistencyError.
				self assert: (view at: 'extra') equals: 101.
				r at: 'offset' put: 3.
				self assert: r ksBytes equals: #[ 3 42 100 9 101 ] ]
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
KSWriteTest >> testGrowBeforeCondition [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: data, terminator: 0, type: part}
 - {id: tail, type: u1, if: _io.pos == 4}
types:
 part:
  seq:
   - {id: x, type: u1}
instances:
 last: {io: data._io, pos: 1, type: u1}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('a' -> 7).
								 ('data' -> (Dictionary newFrom: { ('x' -> 1) })).
								 ('tail' -> 3).
								 ('last' -> 9) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 7 1 9 0 3 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testGrowBeforeSize [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: data, terminator: 0, type: part}
 - {id: tail, size: _io.pos - 3}
types:
 part:
  seq:
   - {id: x, type: u1}
instances:
 last: {io: data._io, pos: 1, type: u1}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('a' -> 7).
								 ('data' -> (Dictionary newFrom: { ('x' -> 1) })).
								 ('tail' -> #[ 3 ]).
								 ('last' -> 9) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 7 1 9 0 3 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testGrowDelimitedChild [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: data, terminator: 0, type: part}
 - {id: tail, type: u1}
types:
 part:
  seq:
   - {id: x, type: u1}
instances:
 last: {io: data._io, pos: 1, type: u1}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('a' -> 7).
								 ('data' -> (Dictionary newFrom: { ('x' -> 1) })).
								 ('tail' -> 3).
								 ('last' -> 9) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 7 1 9 0 3 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testGrowDelimitedChildBeforeValidation [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: data, terminator: 0, type: part}
 - {id: tail, type: u1, valid: {expr: _io.pos == 5}}
types:
 part:
  seq:
   - {id: x, type: u1}
instances:
 last: {io: data._io, pos: 1, type: u1}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('a' -> 7).
								 ('data' -> (Dictionary newFrom: { ('x' -> 1) })).
								 ('tail' -> 3).
								 ('last' -> 9) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 7 1 9 0 3 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testGrowDelimitedChildInvalidPosition [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: data, terminator: 0, type: part}
 - {id: tail, type: u1, valid: {expr: _io.pos == 4}}
types:
 part:
  seq:
   - {id: x, type: u1}
instances:
 last: {io: data._io, pos: 1, type: u1}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('a' -> 7).
								 ('data' -> (Dictionary newFrom: { ('x' -> 1) })).
								 ('tail' -> 3).
								 ('last' -> 9) })
					arguments: #(  ).
				self should: [ r ksBytes ] raise: KSConsistencyError withExceptionDo: [ :error | self assert: error path equals: 'tail' ] ]
]

{ #category : 'tests' }
KSWriteTest >> testInactiveOpaqueInstance [

	self
		using: 'meta: {id: pack, ks-opaque-types: true}
seq:
 - {id: n, type: u1}
instances:
 view: {if: n == 1, pos: 1, type: unknown_part}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 0 ]).
				self assert: (r at: 'view') isNil.
				self assert: r ksBytes equals: #[ 0 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testInstanceDestinationPosition [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: body, size: 2, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}
instances:
 last: {io: body._io, pos: 1, type: u1, valid: {expr: body._io.pos == 2}}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 7 1 2 ]).
				self assert: (r at: 'last') equals: 2.
				r at: 'last' put: 3.
				self assert: r ksBytes equals: #[ 7 1 3 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testInstanceOwnerPosition [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: body, size: 2, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}
instances:
 last: {io: body._io, pos: 1, type: u1, valid: {expr: _io.pos == 3}}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 7 1 2 ]).
				self assert: (r at: 'last') equals: 2.
				r at: 'last' put: 3.
				self assert: r ksBytes equals: #[ 7 1 3 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testInvalidateMovedView [

	self moveViewIn: #[ 1 42 100 43 101 ] do: [ :r :view |
			view at: 'extra'.
			r ksCheck.
			self assert: (view at: 'extra') equals: 101 ]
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
KSWriteTest >> testLateWriteToTerminatedChild [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: data, terminator: 0, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}
instances:
 last: {io: data._io, pos: 1, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 7 1 2 0 ]).
				r at: 'last' put: 9.
				self assert: r ksBytes equals: #[ 7 1 9 0 ] ]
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
KSWriteTest >> testLittleEndianPrefix [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: b5be}'
		do: [ :r |
				r ksReadFrom: ((KSStream on: #[ 5 92 ])
						 readBitsLe: 3;
						 yourself).
				self assert: r ksBytes equals: #[ 5 92 ].
				r at: 'a' put: 3.
				self assert: r ksBytes equals: #[ 29 92 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testMalformedText [

	self withLazyKoreanFieldDo: [ :r |
			r ksReadFrom: (KSStream on: #[ 164 64 0 164 212 ]).
			self assert: (r at: 'title') equals: '一'.
			self should: [ r at: 'tail' ] raise: KSEncodingError withExceptionDo: [ :error | self assert: error path equals: 'tail' ].
			self assert: r preservesFileOnErrorAt: 'tail' ].
	self
		using: 'meta: {id: broken}
seq:
 - {id: title, type: strz, encoding: Big5}'
		do: [ :r |
				self
					should: [ r ksReadFrom: (KSStream on: #[ 65 164 0 ]) ]
					raise: KSEncodingError
					withExceptionDo: [ :error | self assert: error path equals: 'title' ] ]
]

{ #category : 'tests' }
KSWriteTest >> testMidByteStart [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: b5be}'
		do: [ :r |
				r ksReadFrom: ((KSStream on: #[ 161 92 77 ])
						 readBitsBe: 3;
						 yourself).
				self assert: (r ksEditCopy at: 'a') equals: 1.
				r at: 'a' put: 3.
				self assert: r ksBytes equals: #[ 163 92 77 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testMidByteStartLittle [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: b5le}'
		do: [ :r |
				r ksReadFrom: ((KSStream on: #[ 13 92 77 ])
						 readBitsLe: 3;
						 yourself).
				self assert: (r ksEditCopy at: 'a') equals: 1.
				r at: 'a' put: 3.
				self assert: r ksBytes equals: #[ 29 92 77 ] ]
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
KSWriteTest >> testMixedBitPrefix [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: b3be}'
		do: [ :r |
				r ksReadFrom: ((KSStream on: #[ 165 92 ])
						 readBitsLe: 3;
						 readBitsBe: 2;
						 yourself).
				self assert: (r ksEditCopy at: 'a') equals: 4.
				self assert: r ksBytes equals: #[ 165 92 ].
				r at: 'a' put: 1.
				self assert: r ksBytes equals: #[ 141 92 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testMoveAfterEdit [

	self
		using: 'meta: {id: pack}
seq:
 - {id: offset, type: u1}
instances:
 view: {pos: offset, size: 2, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 100 43 101 ]).
				(r at: 'view') at: 'x' put: 9.
				r at: 'offset' put: 3.
				self assert: r ksBytes equals: #[ 3 42 100 9 101 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testMoveAfterReplacement [

	self
		using: 'meta: {id: pack}
seq:
 - {id: offset, type: u1}
instances:
 view: {pos: offset, size: 2, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 100 43 101 ]).
				r at: 'view' put: (Dictionary newFrom: { ('x' -> 9) }).
				r at: 'offset' put: 3.
				self assert: r ksBytes equals: #[ 3 42 100 9 101 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testMoveLazyChild [

	self
		using: 'meta: {id: pack}
seq:
 - {id: offset, type: u1}
instances:
 view: {pos: offset, size: 2, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 100 ]).
				r
					at: 'offset' put: 3;
					at: 'view' put: (Dictionary newFrom: { ('x' -> 7) }).
				self assert: r ksBytes equals: #[ 3 42 100 7 0 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testMoveUnsizedView [

	self
		using: 'meta: {id: pack}
seq:
 - {id: body, type: part}
types:
 part:
  seq:
   - {id: offset, type: u1}
  instances:
   view: {pos: offset, type: middle}
 middle:
  seq:
   - {id: inner, size: 2, type: child}
 child:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				#( #[ 1 42 100 43 101 ] #[ 1 42 100 ] ) with: #( #[ 3 42 100 9 101 ] #[ 3 42 100 9 0 ] ) do: [ :bytes :expected |
						| record |
						record := r ksIdentity newStruct.
						record ksReadFrom: (KSStream on: bytes).
						record at: 'body' put: (Dictionary newFrom: {
									 ('offset' -> 3).
									 ('view' -> (Dictionary newFrom: { ('inner' -> (Dictionary newFrom: { ('x' -> 9) })) })) }).
						self assert: record ksBytes equals: expected ] ]
]

{ #category : 'tests' }
KSWriteTest >> testMoveViewInsideReplacement [

	self
		using: 'meta: {id: pack}
seq:
 - {id: body, type: part}
types:
 part:
  seq:
   - {id: offset, type: u1}
  instances:
   view: {pos: offset, size: 2, type: child}
 child:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				#( #[ 1 42 100 43 101 ] #[ 1 42 100 ] ) with: #( #[ 3 42 100 9 101 ] #[ 3 42 100 9 0 ] ) do: [ :bytes :expected |
						| record |
						record := r ksIdentity newStruct.
						record ksReadFrom: (KSStream on: bytes).
						record at: 'body' put: (Dictionary newFrom: {
									 ('offset' -> 3).
									 ('view' -> (Dictionary newFrom: { ('x' -> 9) })) }).
						self assert: record ksBytes equals: expected ] ]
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
KSWriteTest >> testOppositeBitOrder [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: b5le}'
		do: [ :r |
				r ksReadFrom: ((KSStream on: #[ 160 92 77 ])
						 readBitsBe: 3;
						 yourself).
				self assert: r ksBytes equals: #[ 160 92 77 ].
				r at: 'a' put: 3.
				self assert: r ksBytes equals: #[ 163 92 77 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testOversizedConstants [

	self
		using: 'meta: {id: pack}
seq:
 - {id: parts, type: part, repeat: expr, repeat-expr: 4}
types:
 part:
  seq:
   - {id: data, contents: ABCDEFGHIJKLMNOPQRSTUVWXYZabcdef, repeat: expr, repeat-expr: 1000000}'
		do: [ :r |
				r ksBuild: (Dictionary newFrom: { ('parts' -> ((1 to: 4) collect: [ :i | Dictionary new ])) }) arguments: #(  ).
				self should: [ r ksBytes ] raise: KSConsistencyError withExceptionDo: [ :e |
						self assert: e path equals: 'parts[0].data'.
						self assert: (e reason includesSubstring: 'allocation limit') ] ]
]

{ #category : 'tests' }
KSWriteTest >> testParsedCountedDefault [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: magic, contents: A, if: n > 0, repeat: expr, repeat-expr: n}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 0 ]).
				r at: 'n' put: 2.
				self assert: r ksBytes equals: #[ 2 65 65 ].
				self assert: (r at: 'magic') size equals: 2.
				r at: 'n' put: 0.
				self assert: (r at: 'magic') isNil.
				self assert: r ksBytes equals: #[ 0 ].
				r at: 'n' put: 1.
				self assert: (r at: 'magic') size equals: 1.
				self assert: r ksBytes equals: #[ 1 65 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testPositionAfterRawSwitch [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
instances:
 views:
  pos: 1
  size: 2
  repeat: expr
  repeat-expr: 2
  type:
   switch-on: _index
   cases:
    1: part
types:
 part:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 7 42 100 43 101 ]).
				r at: 'views' put: {
						#[ 42 100 ].
						(Dictionary newFrom: { ('x' -> 9) }) }.
				self assert: r ksBytes equals: #[ 7 42 100 9 101 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testPositionedConstant [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
instances:
 b: {pos: 1, contents: ABC}'
		do: [ :r |
				r ksBuild: (Dictionary newFrom: { ('a' -> 7) }) arguments: #(  ).
				self assert: (r at: 'b') equals: #[ 65 66 67 ].
				self assert: r ksBytes equals: #[ 7 65 66 67 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testPositionedSourceKey [

	self
		using: 'meta: {id: pack}
seq:
 - {id: offset, type: u1}
instances:
 view: {pos: offset, size: 2, process: xor(_io.pos), type: part}
types:
 part:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 100 ]).
				r at: 'view' put: (Dictionary newFrom: { ('x' -> 9) }).
				self assert: r ksBytes equals: #[ 1 10 100 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testPositionedSourceSize [

	self
		using: 'meta: {id: pack}
seq:
 - {id: offset, type: u1}
instances:
 view: {pos: 2, size: _io.pos, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 100 101 ]).
				r at: 'view' put: (Dictionary newFrom: { ('x' -> 9) }).
				self assert: r ksBytes equals: #[ 1 42 9 101 ] ]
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
KSWriteTest >> testPreviewConditionalMagic [

	self
		using: 'meta: {id: pack}
seq:
 - {id: flag, type: u1}
 - {id: magic, contents: ABC, if: flag == 1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 0 ]).
				r at: 'flag' put: 1.
				self assert: ((KSWritePreview new textFor: r) includesSubstring: 'Byte offset').
				self assert: (r at: 'magic') equals: #[ 65 66 67 ].
				r at: 'flag' put: 0.
				self assert: r ksBytes equals: #[ 0 ].
				self assert: (r at: 'magic') isNil.
				r at: 'flag' put: 1.
				r ksCheck.
				self assert: r ksBytes equals: #[ 1 65 66 67 ].
				r at: 'magic' put: #[ 65 66 67 ].
				r at: 'flag' put: 0.
				self should: [ r ksBytes ] raise: KSConsistencyError ]
]

{ #category : 'tests' }
KSWriteTest >> testPreviewGrowingRepeat [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: data, type: u1, repeat: expr, repeat-expr: n}
 - {id: tail, type: u1, if: n == 1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 43 ]).
				r
					at: 'n' put: 2;
					at: 'data' put: #( 42 43 );
					at: 'tail' put: nil.
				self assert: r ksBytes equals: #[ 2 42 43 ].
				self assert: ((KSWritePreview new textFor: r) lines includes: 'data') ]
]

{ #category : 'tests' }
KSWriteTest >> testPreviewInactiveField [

	self
		using: 'meta: {id: pack}
seq:
 - {id: tag, type: u1}
 - {id: data, size: 2, if: tag == 1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 100 ]).
				r
					at: 'tag' put: 0;
					at: 'data' put: nil.
				self assert: ((KSWritePreview new textFor: r) lines includes: 'data') ]
]

{ #category : 'tests' }
KSWriteTest >> testPreviewNewField [

	self
		using: 'meta: {id: pack}
seq:
 - {id: tag, type: u1}
 - {id: first, type: u1, if: tag == 1}
 - {id: second, type: u1, if: tag == 2}'
		do: [ :r |
				| lines |
				r ksReadFrom: (KSStream on: #[ 1 42 ]).
				r
					at: 'tag' put: 2;
					at: 'first' put: nil;
					at: 'second' put: 42.
				lines := (KSWritePreview new textFor: r) lines.
				self assert: (lines includes: 'first').
				self assert: (lines includes: 'second') ]
]

{ #category : 'tests' }
KSWriteTest >> testPreviewRemoval [

	self
		using: 'meta: {id: pack}
seq:
 - {id: data, size-eos: true}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 2 3 ]).
				r at: 'data' put: #[ 1 2 ].
				self assert: ((KSWritePreview new textFor: r) lines includes: 'data') ]
]

{ #category : 'tests' }
KSWriteTest >> testPreviewRemovedRepeat [

	self
		using: 'meta: {id: pack}
seq:
 - {id: data, type: u1, repeat: eos}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 2 3 ]).
				r at: 'data' put: #( 1 2 ).
				self assert: ((KSWritePreview new textFor: r) lines includes: 'data') ]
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
KSWriteTest >> testReadAfterExtendingView [

	self moveViewIn: #[ 1 42 100 ] do: [ :r :view |
			self assert: r ksBytes equals: #[ 3 42 100 9 0 ].
			self assert: (view at: 'extra') equals: 0.
			view at: 'extra' put: 1.
			self assert: r ksBytes equals: #[ 3 42 100 9 1 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testReadAfterMovingView [

	self moveViewIn: #[ 1 42 100 43 101 ] do: [ :r :view |
			| output |
			output := r ksBytes.
			self assert: output equals: #[ 3 42 100 9 101 ].
			output at: 5 put: 222.
			self assert: (r at: 'view') identicalTo: view.
			self assert: (view at: 'extra') equals: 101.
			view at: 'extra' put: (view at: 'extra') + 1.
			self assert: r ksBytes equals: #[ 3 42 100 9 102 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testRepairLazyChild [

	self
		using: 'meta: {id: pack}
seq:
 - {id: offset, type: u1}
instances:
 view: {pos: offset, size: 2, type: part}
types:
 part:
  seq:
   - {id: x, type: u1, valid: 7}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 100 ]).
				r at: 'view' put: (Dictionary newFrom: { ('x' -> 7) }).
				self assert: r ksBytes equals: #[ 1 7 100 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testRepairRepeatedProcessedView [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
instances:
 views: {pos: 1, type: part, size: 2, process: xor(255), repeat: expr, repeat-expr: 2}
types:
 part:
  seq:
   - {id: x, type: u1, valid: 1}'
		do: [ :r |
				#( #[ 7 254 100 253 101 ] #[ 7 253 100 254 101 ] ) do: [ :bytes |
						| record |
						record := r ksIdentity newStruct.
						record ksReadFrom: (KSStream on: bytes).
						record at: 'views' put: (Array new: 2 withAll: (Dictionary newFrom: { ('x' -> 1) })).
						self assert: record ksBytes equals: #[ 7 254 100 254 101 ] ] ]
]

{ #category : 'tests' }
KSWriteTest >> testRepairRepeatedView [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
instances:
 views: {pos: 1, type: part, size: 2, repeat: expr, repeat-expr: 2}
types:
 part:
  seq:
   - {id: x, type: u1, valid: 1}'
		do: [ :r |
				#( #[ 7 1 100 2 101 ] #[ 7 2 100 1 101 ] ) do: [ :bytes |
						| record |
						record := r ksIdentity newStruct.
						record ksReadFrom: (KSStream on: bytes).
						record at: 'views' put: (Array new: 2 withAll: (Dictionary newFrom: { ('x' -> 1) })).
						self assert: record ksBytes equals: #[ 7 1 100 1 101 ] ] ]
]

{ #category : 'tests' }
KSWriteTest >> testRepeatedByPosition [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: items, contents: ABC, repeat: expr, repeat-expr: _io.pos}
 - {id: body, type: "part(items.size)"}
instances:
 total: {value: items.size}
types:
 part:
  params:
   - {id: len, type: u1}
  seq:
   - {id: text, size: len}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('n' -> 2).
								 ('body' -> (Dictionary newFrom: { ('text' -> #[ 9 ]) })) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 2 65 66 67 9 ].
				self assert: (r at: 'total') equals: 1 ]
]

{ #category : 'tests' }
KSWriteTest >> testRepeatedConditionalConstants [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: items, contents: ABC, repeat: expr, if: n > 0, repeat-expr: n}
 - {id: body, type: "part(items.size)"}
instances:
 total: {value: items.size}
types:
 part:
  params:
   - {id: len, type: u1}
  seq:
   - {id: text, size: len}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('n' -> 2).
								 ('body' -> (Dictionary newFrom: { ('text' -> #[ 9 10 ]) })) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 2 65 66 67 65 66 67 9 10 ].
				self assert: (r at: 'total') equals: 2 ]
]

{ #category : 'tests' }
KSWriteTest >> testRepeatedConstantCursor [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: items, contents: ABC, repeat: expr, repeat-expr: _io.pos}'
		do: [ :r |
				r ksBuild: (Dictionary newFrom: { ('n' -> 2) }) arguments: #(  ).
				self assert: r ksBytes equals: #[ 2 65 66 67 ].
				self assert: (r at: 'items') size equals: 1 ]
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
KSWriteTest >> testRepeatedConstantsArgument [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: items, contents: ABC, repeat: expr, repeat-expr: n}
 - {id: body, type: "part(items.size)"}
instances:
 total: {value: items.size}
types:
 part:
  params:
   - {id: len, type: u1}
  seq:
   - {id: text, size: len}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('n' -> 2).
								 ('body' -> (Dictionary newFrom: { ('text' -> #[ 9 10 ]) })) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 2 65 66 67 65 66 67 9 10 ].
				self assert: (r at: 'total') equals: 2 ]
]

{ #category : 'tests' }
KSWriteTest >> testReplaceChildOnOtherStream [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: body, size: 3, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}
 extra:
  seq:
   - {id: y, type: u1}
  instances:
   z: {pos: 2, type: u1}
instances:
 last: {io: body._io, pos: 1, type: extra}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 7 1 2 3 ]).
				r at: 'last' put: (Dictionary newFrom: {
							 ('y' -> 8).
							 ('z' -> 9) }).
				self assert: (r at: 'last') ksStream identicalTo: (r at: 'body') ksStream.
				self assert: r ksBytes equals: #[ 7 1 8 9 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testReplaceLazyChild [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
instances:
 view: {pos: 1, size: 2, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 100 ]).
				r at: 'view' put: (Dictionary newFrom: { ('x' -> 2) }).
				self assert: r ksBytes equals: #[ 1 2 100 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testReplaceNestedChild [

	self
		using: 'meta: {id: pack}
seq:
 - {id: outer, size: 3, type: part}
types:
 part:
  seq:
   - {id: inner, size: 2, type: sub}
 sub:
  seq:
   - {id: x, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 1 42 100 ]).
				r at: 'outer' put: (Dictionary newFrom: { ('inner' -> (Dictionary newFrom: { ('x' -> 2) })) }).
				self assert: r ksBytes equals: #[ 2 42 100 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testReplaceUnterminated [

	self
		using: 'meta: {id: pack}
seq:
 - {id: data, size-eos: true, type: part}
types:
 part:
  seq:
   - {id: x, type: u1}
   - {id: text, terminator: 0, eos-error: false}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 7 65 66 ]).
				r at: 'data' put: (Dictionary newFrom: {
							 ('x' -> 8).
							 ('text' -> #[ 65 66 ]) }).
				self assert: r ksBytes equals: #[ 8 65 66 ] ]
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
KSWriteTest >> testRevisitedViewChangesBranch [

	self
		using: 'meta: {id: pack}
seq:
 - {id: ptr, type: u1}
 - {id: start, type: wrapper}
types:
 wrapper:
  seq:
   - {id: flag, type: u1}
  instances:
   node: {pos: 2, type: node}
 node:
  seq:
   - {id: x, type: u1}
  instances:
   link: {pos: 3, type: wrapper, if: _parent.flag == 1}
   data: {pos: _root.ptr, type: u1, if: _parent.flag == 0}'
		do: [ :r |
				| file |
				r ksReadFrom: (KSStream on: #[ 2 1 7 0 ]).
				self assert: r ksBytes equals: #[ 2 1 7 0 ].
				r at: 'ptr' put: 4.
				file := FileSystem memory root / 'out'.
				self
					should: [ r ksWriteFile: file ]
					raise: KSConsistencyError
					withExceptionDo: [ :e | self assert: e path equals: 'start.node.link.node.data' ].
				self deny: file exists ]
]

{ #category : 'tests' }
KSWriteTest >> testSharedViewWithDifferentAncestors [

	self
		using: 'meta: {id: pack}
seq:
 - {id: parts, type: part, repeat: expr, repeat-expr: 2}
types:
 part:
  seq:
   - {id: offset, type: u1}
  instances:
   view: {pos: 2, type: header}
 header:
  seq:
   - {id: x, type: u1}
  instances:
   sub: {pos: 2, type: leaf}
 leaf:
  seq:
   - {id: y, type: u1}
  instances:
   child: {pos: _parent._parent.offset, type: u1}'
		do: [ :r |
				| file |
				file := FileSystem memory root / 'out'.
				file binaryWriteStreamDo: [ :out | out nextPutAll: #[ 2 2 42 ] ].
				r ksReadFrom: (KSStream on: #[ 2 2 42 ]).
				self assert: r ksBytes equals: #[ 2 2 42 ].
				(r at: 'parts') second at: 'offset' put: 3.
				self
					should: [ r ksBytes ]
					raise: KSConsistencyError
					withExceptionDo: [ :e | self assert: e path equals: 'parts[1].view.sub.child' ].
				self should: [ r ksWriteFile: file ] raise: KSConsistencyError.
				self assert: (file binaryReadStreamDo: [ :in | in upToEnd ]) equals: #[ 2 2 42 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testSharedViewWithDifferentParents [

	self
		using: 'meta: {id: pack}
seq:
 - {id: parts, type: part, repeat: expr, repeat-expr: 2}
types:
 part:
  seq:
   - {id: offset, type: u1}
  instances:
   view: {pos: 0, type: header}
 header:
  seq:
   - {id: x, type: u1}
  instances:
   child: {pos: _parent.offset, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 0 1 ]).
				self assert: r ksBytes equals: #[ 0 1 ].
				(r at: 'parts') second at: 'offset' put: 2.
				self
					should: [ r ksBytes ]
					raise: KSConsistencyError
					withExceptionDo: [ :e | self assert: e path equals: 'parts[1].view.child' ] ]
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
KSWriteTest >> testSingleConditionalConstant [

	self
		using: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: items, contents: ABC, if: n > 0}
 - {id: body, type: "part(items.size)"}
instances:
 total: {value: items.size}
types:
 part:
  params:
   - {id: len, type: u1}
  seq:
   - {id: text, size: len}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('n' -> 1).
								 ('body' -> (Dictionary newFrom: { ('text' -> #[ 9 10 11 ]) })) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 1 65 66 67 9 10 11 ].
				self assert: (r at: 'total') equals: 3 ]
]

{ #category : 'tests' }
KSWriteTest >> testSizeUsedByLaterField [

	self
		using: 'meta: {id: pack}
seq:
 - {id: data, type: part, size: 2}
 - {id: tail, size: data.total}
types:
 part:
  seq:
   - {id: x, type: u1}
  instances:
   total: {value: _io.size}'
		do: [ :r |
				r
					ksBuild: (Dictionary newFrom: {
								 ('data' -> (Dictionary newFrom: { ('x' -> 7) })).
								 ('tail' -> #[ 3 4 ]) })
					arguments: #(  ).
				self assert: r ksBytes equals: #[ 7 0 3 4 ].
				self assert: (r ksBytesOfSize: 4) equals: #[ 7 0 3 4 ].
				self assert: (r valueAt: 'data.total') equals: 0 ]
]

{ #category : 'tests' }
KSWriteTest >> testSizedConstants [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, contents: A, repeat: expr, repeat-expr: _io.size}'
		do: [ :r |
				r ksBuild: Dictionary new arguments: #(  ).
				self assert: (r ksBytesOfSize: 3) equals: #[ 65 65 65 ].
				self assert: (r at: 'a') size equals: 3.
				self assert: (r ksBytesOfSize: 2) equals: #[ 65 65 ].
				self assert: (r at: 'a') size equals: 2 ]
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
KSWriteTest >> testTerminatorBeforeTail [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
 - {id: data, terminator: 0, eos-error: false}
 - {id: b, type: u1}'
		do: [ :r |
				r ksReadFrom: (KSStream on: #[ 7 65 0 8 ]).
				r at: 'data' put: #[ 65 66 67 ].
				self assert: r ksBytes equals: #[ 7 65 66 67 0 8 ] ]
]

{ #category : 'tests' }
KSWriteTest >> testUnencodableText [

	self withLazyKoreanFieldDo: [ :r |
			r ksReadFrom: (KSStream on: #[ 164 64 0 176 161 ]).
			r at: 'title' put: '€'.
			self assert: r preservesFileOnErrorAt: 'title'.
			r
				at: 'title' put: '一';
				at: 'tail' put: '😀'.
			self assert: r preservesFileOnErrorAt: 'tail' ]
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
KSWriteTest >> testValidateNestedLazyView [

	self
		using: 'meta: {id: pack}
seq:
 - {id: a, type: u1}
instances:
 view: {pos: 0, type: part}
types:
 part:
  seq:
   - {id: x, type: u1, valid: 1}'
		do: [ :r |
				| file |
				r ksReadFrom: (KSStream on: #[ 1 ]).
				self assert: (r valueAt: 'view.x') equals: 1.
				r at: 'a' put: 2.
				file := FileSystem memory root / 'out'.
				self should: [ r ksWriteFile: file ] raise: KSConsistencyError withExceptionDo: [ :e | self assert: e path equals: 'view.x' ].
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

{ #category : 'tests' }
KSWriteTest >> withLazyKoreanFieldDo: block [

	self
		using: 'meta: {id: labels}
seq:
 - {id: title, type: strz, encoding: Big5}
instances:
 tail: {pos: 3, type: str, encoding: EUC-KR, size: 2}'
		do: block
]
