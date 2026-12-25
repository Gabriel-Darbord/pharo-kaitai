"
I am the test of the class whose name I start with.
"
Class {
	#name : 'KSHexPageTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'tests' }
KSHexPageTest >> testIntervals [
	"A field on two lines has four parts."

	| page text |
	page := KSHexPage on: ((64 to: 104) as: ByteArray) at: 0.
	text := page text.
	self
		assert: ((page intervalsFrom: 14 to: 17) collect: [ :each | text copyFrom: each first to: each last ])
		equals: #( '4E 4F' 'NO' '50 51' 'PQ' )
]

{ #category : 'tests' }
KSHexPageTest >> testNoBytes [

	| page |
	page := KSHexPage on: #[  ] at: 0.
	self assert: page text equals: ''.
	self assert: page isLast.
	self assertEmpty: (page intervalsFrom: 0 to: -1)
]

{ #category : 'tests' }
KSHexPageTest >> testOffsetsAndPlacesInTheText [
	"Both the digits and the character of a byte lead to it."

	| page text |
	page := KSHexPage on: ((0 to: 99) as: ByteArray) at: 0.
	text := page text.
	0 to: 99 do: [ :offset |
			self assert: (page offsetAt: (page indexOf: offset)) equals: offset.
			self
				assert: (text copyFrom: (page indexOf: offset) to: (page indexOf: offset) + 1)
				equals: (offset printStringBase: 16 length: 2 padded: true).
			self assert: (page offsetAt: (page intervalsFrom: offset to: offset) second first) equals: offset ].
	self assert: (page offsetAt: 1) isNil.
	self assert: (page offsetAt: text size) isNil
]

{ #category : 'tests' }
KSHexPageTest >> testPagesOfALargeArray [

	| page |
	page := KSHexPage on: (ByteArray new: 10000) at: 5000.
	self assert: page start equals: 4096.
	self assert: (page includes: 5000).
	self deny: page isFirst.
	self deny: page isLast.
	self assert: page previous isFirst.
	self assert: page next isLast.
	self assert: page next end equals: 10000.
	self assert: (page offsetAt: (page indexOf: 5000)) equals: 5000.
	self assertEmpty: (page intervalsFrom: 0 to: 100)
]

{ #category : 'tests' }
KSHexPageTest >> testText [

	| lines |
	lines := (KSHexPage on: #[ 0 255 65 ] , (ByteArray new: 14) at: 0) text lines.
	self assert: lines size equals: 2.
	self assert: lines first equals: '00000000  00 FF 41 00 00 00 00 00 00 00 00 00 00 00 00 00  ..A.............'.
	self assert: lines second equals: '00000010  00                                               .'
]
