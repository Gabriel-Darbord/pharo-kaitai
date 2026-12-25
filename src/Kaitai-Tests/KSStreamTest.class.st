"
I am the test of the class whose name I start with.
"
Class {
	#name : 'KSStreamTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'tests' }
KSStreamTest >> testBitsAcrossBytes [

	| stream |
	stream := KSStream on: #[ 2r10000001 2r11000011 2r11111111 ].
	self assert: (stream readBitsBe: 12) equals: 2r100000011100.
	self assert: (stream readBitsBe: 5) equals: 2r00111.
	stream := KSStream on: #[ 2r10000001 2r11000011 ].
	self assert: (stream readBitsLe: 12) equals: 2r001110000001.
	self assert: (stream readBitsLe: 4) equals: 2r1100
]

{ #category : 'tests' }
KSStreamTest >> testBytesStartAtAByte [
	"What is left of a byte that was read in part is passed over."

	| stream |
	stream := KSStream on: #[ 255 7 ].
	stream readBitsBe: 1.
	self assert: stream readU1 equals: 7
]

{ #category : 'tests' }
KSStreamTest >> testIntegersOfEightBytes [

	| bytes |
	bytes := #[ 255 0 0 0 0 0 0 1 ].
	self assert: (KSStream on: bytes) readU8be equals: 16rFF00000000000001.
	self assert: (KSStream on: bytes) readU8le equals: 16r01000000000000FF.
	self assert: (KSStream on: bytes) readS8be equals: 16rFF00000000000001 - (1 bitShift: 64)
]

{ #category : 'tests' }
KSStreamTest >> testMissingTerminator [

	self
		should: [
				(KSStream on: #[ 1 2 ])
					readBytesUpTo: #[ 0 ]
					include: false
					consume: true
					eosError: true ]
		raise: KSNoTerminatorError.
	self
		assert: ((KSStream on: #[ 1 2 ])
				 readBytesUpTo: #[ 0 ]
				 include: false
				 consume: true
				 eosError: false)
		equals: #[ 1 2 ]
]

{ #category : 'tests' }
KSStreamTest >> testSubstreamIsAWindow [

	| stream part |
	stream := KSStream on: #[ 1 2 3 4 ].
	stream readU1.
	part := stream substream: 2.
	self assert: part readU2be equals: 16r0203.
	self assert: part atEnd.
	self should: [ part readU1 ] raise: KSEndOfStreamError.
	self assert: stream readU1 equals: 4.
	self assert: part offset equals: 3
]

{ #category : 'tests' }
KSStreamTest >> testTerminatorOfTwoBytes [
	"A terminator is looked for at multiples of its size."

	| stream |
	stream := KSStream on: #[ 65 0 0 66 0 0 9 ].
	self
		assert: (stream
				 readBytesUpTo: #[ 0 0 ]
				 include: false
				 consume: true
				 eosError: true)
		equals: #[ 65 0 0 66 ].
	self assert: stream readU1 equals: 9
]

{ #category : 'tests' }
KSStreamTest >> testTooManyBytes [
	"A size from damaged data must not take memory before it is checked."

	self should: [ (KSStream on: #[ 1 ]) readBytes: 1 << 60 ] raise: KSEndOfStreamError.
	self should: [ (KSStream on: #[ 1 ]) readBytes: -1 ] raise: KSReadError.
	self should: [ (KSStream on: #[ 1 ]) readBitsBe: 1 << 60 ] raise: KSEndOfStreamError.
	self should: [ (KSStream on: #[ 1 ]) position: -1 ] raise: KSReadError
]
