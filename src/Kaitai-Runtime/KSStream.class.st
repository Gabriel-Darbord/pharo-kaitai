"
I read numbers, bits and byte arrays from a ByteArray, or from a part of one.

	(KSStream on: #[ 16r12 16r34 16r56 ]) readU2be    ""16r1234""

A substream is a stream of its own on a part of the same bytes: nothing is copied, and I still know my place in the whole.

	| stream part |
	stream := KSStream on: #[ 1 2 3 4 ].
	stream readU1.
	part := stream substream: 2.
	part readU1.       ""2""
	part position.     ""1""
	part offset.       ""2""

Bits are read one field after the other, from the high bit down (#readBitsBe:) or from the low bit up (#readBitsLe:). Every other read starts at the next whole byte.

My #session is shared with my substreams and holds the limits of one read.
"
Class {
	#name : 'KSStream',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'start',
		'limit',
		'position',
		'bits',
		'bitCount',
		'session',
		'writingSize',
		'pendingLow'
	],
	#category : 'Kaitai-Runtime-Streams',
	#package : 'Kaitai-Runtime',
	#tag : 'Streams'
}

{ #category : 'instance creation' }
KSStream class >> on: aByteArray [

	^ self on: aByteArray session: KSReadSession new
]

{ #category : 'instance creation' }
KSStream class >> on: aByteArray from: start to: end session: aSession [

	^ self new
		  setBytes: aByteArray
		  from: start
		  to: end
		  session: aSession
]

{ #category : 'instance creation' }
KSStream class >> on: aByteArray session: aSession [
	"Answer a stream on the data of a whole read."

	aSession data: aByteArray.
	^ self
		  on: aByteArray
		  from: 0
		  to: aByteArray size
		  session: aSession
]

{ #category : 'instance creation' }
KSStream class >> onFile: aFileReference [
	"Answer a stream on all bytes of a file, given as a file reference or as a path."

	^ self on: (aFileReference asFileReference binaryReadStreamDo: [ :in | in upToEnd ])
]

{ #category : 'writing' }
KSStream >> adoptSourceFrom: verified [
	"Retain the stream identity and read limits shared by the user's records."

	bytes := verified bytes.
	start := verified offset - verified position.
	limit := start + verified size.
	self resumeAtBit: verified relativeBitOffset low: verified pendingLow
]

{ #category : 'private' }
KSStream >> advance: anInteger [
	"Move over a number of bytes, and answer the index before the first of them. No byte at all can be read everywhere, also behind my end."

	| first |
	self align.
	anInteger < 0 ifTrue: [
		^ self fail: (String streamContents: [ :stream | stream << 'the size ' << anInteger printString << ' is negative' ]) ].
	(anInteger > 0 and: [ limit - position < anInteger ]) ifTrue: [ ^ self failNeeding: anInteger ].
	first := position.
	position := first + anInteger.
	^ first
]

{ #category : 'positioning' }
KSStream >> align [
	"Forget the bits left in the current byte."

	bitCount = 0 ifTrue: [ ^ self ].
	bitCount := 0.
	bits := 0
]

{ #category : 'testing' }
KSStream >> atEnd [

	^ bitCount = 0 and: [ self position >= self size ]
]

{ #category : 'positioning' }
KSStream >> bitOffset [
	"Answer my position in the whole byte array, in bits."

	^ position * 8 - bitCount
]

{ #category : 'accessing' }
KSStream >> bytes [
	"Answer the whole byte array I read from. I may be a stream on only a part of it."

	^ bytes
]

{ #category : 'accessing' }
KSStream >> contents [

	^ self copyFrom: start to: limit
]

{ #category : 'private' }
KSStream >> copyFrom: first to: end [

	^ end > first
		  ifTrue: [ bytes copyFrom: first + 1 to: end ]
		  ifFalse: [ #[  ] ]
]

{ #category : 'writing' }
KSStream >> duringWrite: block [

	| saved count pending previousSize low |
	low := pendingLow.
	previousSize := writingSize.
	saved := position.
	count := bitCount.
	pending := bits.
	^ block ensure: [
			  pendingLow := low.
			  writingSize := previousSize.
			  position := saved.
			  bitCount := count.
			  bits := pending ]
]

{ #category : 'private' }
KSStream >> endFrom: first to: end strip: aByte upTo: aTerminator include: aBoolean [
	"Answer where the content of a field of fixed size ends. The pad bytes go first, then the terminator is looked for."

	| last index |
	last := end.
	aByte ifNotNil: [ [ last > first and: [ (bytes at: last) = aByte ] ] whileTrue: [ last := last - 1 ] ].
	aTerminator ifNil: [ ^ last ].
	index := self indexOf: aTerminator from: first to: last.
	index ifNil: [ ^ last ].
	^ aBoolean
		  ifTrue: [ index + aTerminator size ]
		  ifFalse: [ index ]
]

{ #category : 'private' }
KSStream >> fail: aString [

	^ KSEvaluationError new
		  problem: aString;
		  placeInStream: self;
		  signal
]

{ #category : 'private' }
KSStream >> failNeeding: anInteger [

	^ KSEndOfStreamError new
		  requested: anInteger available: self remaining;
		  placeInStream: self;
		  signal
]

{ #category : 'private' }
KSStream >> findTerminator: aTerminator include: include consume: consume eosError: eosError [
	"Answer where the content of a delimited field ends, and move behind what the field takes."

	| index |
	index := self indexOf: aTerminator from: position to: limit.
	index ifNil: [
			eosError ifTrue: [
					^ KSNoTerminatorError new
						  requested: aTerminator size available: 0;
						  placeInStream: self;
						  signal ].
			session current ifNotNil: [ :record | record ksNoteMissingTerminator ].
			^ position := position max: limit ].
	position := consume
		            ifTrue: [ index + aTerminator size ]
		            ifFalse: [ index ].
	^ include
		  ifTrue: [ index + aTerminator size ]
		  ifFalse: [ index ]
]

{ #category : 'private' }
KSStream >> floatHigh: high low: low [

	^ (Float new: 2)
		  basicAt: 1 put: high;
		  basicAt: 2 put: low;
		  yourself
]

{ #category : 'private' }
KSStream >> indexOf: aTerminator from: first to: end [
	"Answer the index before the terminator, or nil. It is only looked for at multiples of its own size."

	| unit byte index |
	unit := aTerminator size.
	byte := aTerminator at: 1.
	index := first.
	[ index + unit <= end ] whileTrue: [
			((bytes at: index + 1) = byte and: [ (2 to: unit) allSatisfy: [ :each | (bytes at: index + each) = (aTerminator at: each) ] ])
				ifTrue: [ ^ index ].
			index := index + unit ].
	^ nil
]

{ #category : 'initialization' }
KSStream >> initialize [

	super initialize.
	bits := 0.
	pendingLow := 0.
	bitCount := 0
]

{ #category : 'testing' }
KSStream >> isUnpacked [
	"Answer whether my bytes come from a `process` and not from the data itself."

	^ bytes ~~ session data
]

{ #category : 'positioning' }
KSStream >> offset [
	"Answer my position in the whole byte array."

	^ position
]

{ #category : 'writing' }
KSStream >> pendingLow [
	"Number of bits taken from the low end of the pending byte."

	^ bitCount = 0
		  ifTrue: [ 0 ]
		  ifFalse: [ pendingLow ]
]

{ #category : 'positioning' }
KSStream >> position [
	"Answer how many bytes lie before the next one. A byte of which some bits were read counts as read."

	^ position - start
]

{ #category : 'positioning' }
KSStream >> position: anInteger [

	anInteger < 0 ifTrue: [
		^ self fail: (String streamContents: [ :stream | stream << 'the position ' << anInteger printString << ' is negative' ]) ].
	self align.
	position := start + anInteger
]

{ #category : 'printing' }
KSStream >> printOn: aStream [

	super printOn: aStream.
	aStream << '('.
	aStream print: self position.
	aStream << ' of '.
	aStream print: self size.
	aStream << ')'
]

{ #category : 'reading bytes' }
KSStream >> readAllBytes [
	"Answer everything up to my end."

	self align.
	^ self readBytes: self remaining
]

{ #category : 'reading bits' }
KSStream >> readBitsBe: width [
	"Answer the next width bits, of which the first ones are the high bits of the current byte."

	| missing result byteCount index |
	missing := width - bitCount.
	missing <= 0 ifTrue: [
			result := bits bitShift: missing.
			bitCount := 0 - missing.
			bits := bits bitAnd: (1 bitShift: bitCount) - 1.
			^ result ].
	byteCount := missing + 7 // 8.
	limit - position < byteCount ifTrue: [ ^ self failNeeding: byteCount ].
	index := position.
	position := index + byteCount.
	result := bits.
	1 to: byteCount do: [ :each | result := (result bitShift: 8) + (bytes at: index + each) ].
	bitCount := byteCount * 8 - missing.
	pendingLow := 0.
	bits := result bitAnd: (1 bitShift: bitCount) - 1.
	^ result bitShift: 0 - bitCount
]

{ #category : 'reading bits' }
KSStream >> readBitsLe: width [
	"Answer the next width bits, of which the first ones are the low bits of the current byte."

	| missing result byteCount index |
	missing := width - bitCount.
	missing <= 0 ifTrue: [
			result := bits bitAnd: (1 bitShift: width) - 1.
			bits := bits bitShift: 0 - width.
			pendingLow := pendingLow + width.
			bitCount := 0 - missing.
			^ result ].
	byteCount := missing + 7 // 8.
	limit - position < byteCount ifTrue: [ ^ self failNeeding: byteCount ].
	index := position.
	position := index + byteCount.
	result := 0.
	byteCount to: 1 by: -1 do: [ :each | result := (result bitShift: 8) + (bytes at: index + each) ].
	result := (result bitShift: bitCount) + bits.
	bitCount := byteCount * 8 - missing.
	pendingLow := 8 - bitCount.
	bits := result bitShift: 0 - width.
	^ result bitAnd: (1 bitShift: width) - 1
]

{ #category : 'reading bytes' }
KSStream >> readBytes: anInteger [

	| first |
	first := self advance: anInteger.
	^ self copyFrom: first to: position
]

{ #category : 'reading bytes' }
KSStream >> readBytes: anInteger strip: aByte upTo: aTerminator include: aBoolean [
	"Answer the next anInteger bytes without the pad bytes at their end and without what comes behind the terminator. aByte and aTerminator may be nil."

	| first |
	first := self advance: anInteger.
	^ self copyFrom: first to: (self
			   endFrom: first
			   to: position
			   strip: aByte
			   upTo: aTerminator
			   include: aBoolean)
]

{ #category : 'reading bytes' }
KSStream >> readBytesUpTo: aTerminator include: include consume: consume eosError: eosError [
	"Answer the bytes up to a terminator, which is a ByteArray. One of two bytes is only found at even places, as UTF-16 needs."

	| first end |
	self align.
	first := position.
	end := self
		       findTerminator: aTerminator
		       include: include
		       consume: consume
		       eosError: eosError.
	^ self copyFrom: first to: end
]

{ #category : 'reading floats' }
KSStream >> readF4be [

	^ Float fromIEEE32Bit: self readU4be
]

{ #category : 'reading floats' }
KSStream >> readF4le [

	^ Float fromIEEE32Bit: self readU4le
]

{ #category : 'reading floats' }
KSStream >> readF8be [

	| index |
	index := self advance: 8.
	^ self floatHigh: (self wordBeAt: index) low: (self wordBeAt: index + 4)
]

{ #category : 'reading floats' }
KSStream >> readF8le [

	| index |
	index := self advance: 8.
	^ self floatHigh: (self wordLeAt: index + 4) low: (self wordLeAt: index)
]

{ #category : 'reading integers' }
KSStream >> readS1 [

	| value |
	value := self readU1.
	^ value < 16r80
		  ifTrue: [ value ]
		  ifFalse: [ value - 16r100 ]
]

{ #category : 'reading integers' }
KSStream >> readS2be [

	^ self signed: self readU2be bits: 16
]

{ #category : 'reading integers' }
KSStream >> readS2le [

	^ self signed: self readU2le bits: 16
]

{ #category : 'reading integers' }
KSStream >> readS4be [

	^ self signed: self readU4be bits: 32
]

{ #category : 'reading integers' }
KSStream >> readS4le [

	^ self signed: self readU4le bits: 32
]

{ #category : 'reading integers' }
KSStream >> readS8be [

	^ self signed: self readU8be bits: 64
]

{ #category : 'reading integers' }
KSStream >> readS8le [

	^ self signed: self readU8le bits: 64
]

{ #category : 'reading integers' }
KSStream >> readU1 [

	| index |
	bitCount = 0 ifFalse: [ self align ].
	position < limit ifFalse: [ ^ self failNeeding: 1 ].
	index := position + 1.
	position := index.
	^ bytes at: index
]

{ #category : 'reading integers' }
KSStream >> readU2be [

	| index |
	index := self advance: 2.
	^ ((bytes at: index + 1) bitShift: 8) + (bytes at: index + 2)
]

{ #category : 'reading integers' }
KSStream >> readU2le [

	| index |
	index := self advance: 2.
	^ ((bytes at: index + 2) bitShift: 8) + (bytes at: index + 1)
]

{ #category : 'reading integers' }
KSStream >> readU4be [

	^ self wordBeAt: (self advance: 4)
]

{ #category : 'reading integers' }
KSStream >> readU4le [

	^ self wordLeAt: (self advance: 4)
]

{ #category : 'reading integers' }
KSStream >> readU8be [

	| index |
	index := self advance: 8.
	^ ((self wordBeAt: index) bitShift: 32) + (self wordBeAt: index + 4)
]

{ #category : 'reading integers' }
KSStream >> readU8le [

	| index |
	index := self advance: 8.
	^ ((self wordLeAt: index + 4) bitShift: 32) + (self wordLeAt: index)
]

{ #category : 'writing' }
KSStream >> relativeBitOffset [

	^ self position * 8 - bitCount
]

{ #category : 'accessing' }
KSStream >> remaining [
	"Answer how many bytes there are up to my end."

	^ self size - self position max: 0
]

{ #category : 'writing' }
KSStream >> resumeAtBit: offset low: low [

	| high |
	self position: offset // 8.
	high := offset \\ 8 - low.
	high > 0 ifTrue: [ self readBitsBe: high ].
	low > 0 ifTrue: [ self readBitsLe: low ]
]

{ #category : 'accessing' }
KSStream >> session [

	^ session
]

{ #category : 'initialization' }
KSStream >> setBytes: aByteArray from: anInteger to: anotherInteger session: aSession [

	bytes := aByteArray.
	start := anInteger.
	position := anInteger.
	limit := anotherInteger.
	session := aSession
]

{ #category : 'private' }
KSStream >> signed: anInteger bits: width [

	^ (anInteger bitAt: width) = 0
		  ifTrue: [ anInteger ]
		  ifFalse: [ anInteger - (1 bitShift: width) ]
]

{ #category : 'accessing' }
KSStream >> size [

	^ writingSize ifNil: [ limit - start ]
]

{ #category : 'writing' }
KSStream >> stageSource: slice cleanup: actions [
	"Keep this stream's identity for fields that select it through io."

	| oldBytes oldStart oldLimit oldPosition |
	oldBytes := bytes.
	oldStart := start.
	oldLimit := limit.
	oldPosition := position.
	actions add: [
			bytes := oldBytes.
			start := oldStart.
			limit := oldLimit.
			position := oldPosition ].
	bytes := slice bytes.
	start := slice offset - slice position.
	limit := start + slice size.
	position := start
]

{ #category : 'private' }
KSStream >> streamFrom: first to: end [

	^ self class
		  on: bytes
		  from: first
		  to: (end max: first)
		  session: session
]

{ #category : 'reading substreams' }
KSStream >> streamOnUnpacked: aByteArray [
	"Answer a stream on bytes that a `process` made from mine."

	^ self class
		  on: aByteArray
		  from: 0
		  to: aByteArray size
		  session: session
]

{ #category : 'reading substreams' }
KSStream >> substream: anInteger [
	"Answer a stream on the next anInteger bytes, and move over them."

	| first |
	first := self advance: anInteger.
	^ self streamFrom: first to: position
]

{ #category : 'reading substreams' }
KSStream >> substream: anInteger strip: aByte upTo: aTerminator include: aBoolean [

	| first |
	first := self advance: anInteger.
	^ self streamFrom: first to: (self
			   endFrom: first
			   to: position
			   strip: aByte
			   upTo: aTerminator
			   include: aBoolean)
]

{ #category : 'reading substreams' }
KSStream >> substreamToEnd [

	self align.
	^ self substream: self remaining
]

{ #category : 'reading substreams' }
KSStream >> substreamUpTo: aTerminator include: include consume: consume eosError: eosError [

	| first end |
	self align.
	first := position.
	end := self
		       findTerminator: aTerminator
		       include: include
		       consume: consume
		       eosError: eosError.
	^ self streamFrom: first to: end
]

{ #category : 'private' }
KSStream >> wordBeAt: index [
	"Answer the 32-bit integer behind index, high byte first."

	^ ((bytes at: index + 1) bitShift: 24) + ((bytes at: index + 2) bitShift: 16) + ((bytes at: index + 3) bitShift: 8)
	  + (bytes at: index + 4)
]

{ #category : 'private' }
KSStream >> wordLeAt: index [
	"Answer the 32-bit integer behind index, low byte first."

	^ ((bytes at: index + 4) bitShift: 24) + ((bytes at: index + 3) bitShift: 16) + ((bytes at: index + 2) bitShift: 8)
	  + (bytes at: index + 1)
]

{ #category : 'writing' }
KSStream >> writingAtBit: offset [

	position := start + (offset + 7 // 8).
	bitCount := 8 * (position - start) - offset.
	bits := 0
]

{ #category : 'writing' }
KSStream >> writingSize: size [
	"Keep actual byte access bounded by limit while expressions see the destination size."

	writingSize := size
]
