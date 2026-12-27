"
I assemble an output stream. My mask distinguishes untouched bits from writes, including writes that agree with the source. Positions start at zero.

	buffer := KSWriteBuffer new. buffer bits: 5 width: 3 big: true.
"
Class {
	#name : 'KSWriteBuffer',
	#superclass : 'Object',
	#instVars : [
		'data',
		'mask',
		'cursor',
		'extent',
		'limit',
		'budget',
		'source',
		'pending',
		'changes',
		'low',
		'conflict'
	],
	#category : 'Kaitai-Runtime-Writing',
	#package : 'Kaitai-Runtime',
	#tag : 'Writing'
}

{ #category : 'writing' }
KSWriteBuffer >> align [

	cursor := self position * 8
]

{ #category : 'writing' }
KSWriteBuffer >> at: offset do: block [

	| saved previousLow |
	previousLow := low.
	saved := cursor.
	self position: offset.
	^ block ensure: [
			  low := previousLow.
			  cursor := saved ]
]

{ #category : 'writing' }
KSWriteBuffer >> bits: number width: width big: big [
	"Match the reader. Both orders take from the remaining interval of the same byte."

	(number isInteger and: [ number >= 0 and: [ number highBit <= width ] ]) ifFalse: [ self error: 'bit value out of range' ].
	self reserve: cursor + width + 7 // 8.
	1 to: width do: [ :i |
			| bit used index offset |
			offset := cursor + i - 1.
			used := offset \\ 8.
			used = 0 ifTrue: [ low := 0 ].
			bit := 1 bitShift: (big
					        ifTrue: [ 7 - used + low ]
					        ifFalse: [ low ]).
			index := big
				         ifTrue: [ width - i + 1 ]
				         ifFalse: [
						         low := low + 1.
						         i ].
			self put: (number bitAt: index) * bit mask: bit at: offset // 8 + 1 ].
	cursor := cursor + width
]

{ #category : 'writing' }
KSWriteBuffer >> bytes: bytes [

	| start |
	start := self position.
	self reserve: start + bytes size.
	bytes withIndexDo: [ :byte :index | self put: byte mask: 255 at: start + index ].
	cursor := 8 * (start + bytes size)
]

{ #category : 'writing' }
KSWriteBuffer >> changes [

	^ changes
]

{ #category : 'writing' }
KSWriteBuffer >> check: count [

	(count isInteger and: [ count >= 0 ]) ifFalse: [ self error: 'invalid size or offset' ].
	(limit isNotNil and: [ count > limit ]) ifTrue: [
			self error: ('invalid size at byte {1}, requested {2}, available {3}' format: {
						 self position.
						 (count - self position).
						 self remaining }) ].
	(count > 67108864 or: [ count - data size > budget value ]) ifTrue: [ self error: 'write allocation limit' ]
]

{ #category : 'writing' }
KSWriteBuffer >> checkConflict [

	conflict ifNotNil: [ self error: 'conflicting writes at byte ' , conflict printString ]
]

{ #category : 'writing' }
KSWriteBuffer >> completeWith: block [

	(pending ifNil: [ pending := OrderedCollection new ]) add: block
]

{ #category : 'writing' }
KSWriteBuffer >> cursor [

	^ cursor
]

{ #category : 'accessing' }
KSWriteBuffer >> extent [

	^ extent
]

{ #category : 'writing' }
KSWriteBuffer >> finish: originalEnd [

	| length |
	pending ifNotNil: [
			pending do: [ :block | block value ].
			pending := nil ].
	length := self lengthFor: originalEnd.
	self reserve: length.
	^ data first: length
]

{ #category : 'writing' }
KSWriteBuffer >> float: value width: width [

	| word |
	value isNumber ifFalse: [ self error: 'expected a float' ].
	width = 64 ifTrue: [ ^ value asFloat asIEEE64BitWord ].
	word := value asFloat asIEEE32BitWord.
	(value isFinite and: [ (Float fromIEEE32Bit: word) isInfinite ]) ifTrue: [ self error: 'float out of range' ].
	^ word
]

{ #category : 'initialization' }
KSWriteBuffer >> initialize [

	super initialize.
	data := #[  ].
	mask := #[  ].
	changes := 0.
	cursor := 0.
	extent := 0.
	source := #[  ].
	budget := 67108864 asValueHolder
]

{ #category : 'writing' }
KSWriteBuffer >> integer: value signed: signed width: width [

	| lower |
	lower := signed
		         ifTrue: [ (1 bitShift: width - 1) negated ]
		         ifFalse: [ 0 ].
	(value isInteger and: [ value between: lower and: lower + (1 bitShift: width) - 1 ]) ifFalse: [
		self error: 'integer out of range' ].
	^ value bitAnd: (1 bitShift: width) - 1
]

{ #category : 'writing' }
KSWriteBuffer >> lengthFor: originalEnd [

	limit ifNotNil: [ ^ limit ].
	^ originalEnd = self position
		  ifTrue: [ extent max: source size ]
		  ifFalse: [ extent ]
]

{ #category : 'writing' }
KSWriteBuffer >> limit [

	^ limit
]

{ #category : 'writing' }
KSWriteBuffer >> number: value format: format width: width big: big [

	| number |
	number := format = $F
		          ifTrue: [ self float: value width: width ]
		          ifFalse: [ self integer: value signed: format = $S width: width ].
	self align.
	big ifTrue: [ ^ self bits: number width: width big: true ].
	self bits: number width: width big: false
]

{ #category : 'writing' }
KSWriteBuffer >> original: size [

	| start |
	start := self position.
	(start + size > source size or: [ size < 0 ]) ifTrue: [ ^ nil ].
	^ source copyFrom: start + 1 to: start + size
]

{ #category : 'writing' }
KSWriteBuffer >> originalRemaining [

	^ source size - self position max: 0
]

{ #category : 'writing' }
KSWriteBuffer >> position [

	^ cursor + 7 // 8
]

{ #category : 'writing' }
KSWriteBuffer >> position: offset [

	self check: offset.
	cursor := offset * 8
]

{ #category : 'writing' }
KSWriteBuffer >> put: byte mask: bits at: index [

	| old |
	old := data at: index.
	(index > source size or: [ (((source at: index) bitXor: byte) bitAnd: bits) ~= 0 ]) ifTrue: [ changes := changes + 1 ].
	(((old bitXor: byte) bitAnd: bits) bitAnd: (mask at: index)) = 0 ifFalse: [ conflict ifNil: [ conflict := index - 1 ] ].
	data at: index put: ((old bitAnd: 255 - bits) bitOr: byte).
	mask at: index put: ((mask at: index) bitOr: bits)
]

{ #category : 'writing' }
KSWriteBuffer >> remaining [

	^ limit ifNotNil: [ limit - self position ]
]

{ #category : 'writing' }
KSWriteBuffer >> reserve: end [

	| capacity expanded marks |
	self check: end.
	extent := extent max: end.
	end <= data size ifTrue: [ ^ self ].
	capacity := (end max: (data size * 2 max: 32)) min: data size + budget value.
	budget value: budget value - (capacity - data size).
	expanded := ByteArray new: capacity.
	expanded
		replaceFrom: 1
		to: (source size min: capacity)
		with: source
		startingAt: 1.
	expanded
		replaceFrom: 1
		to: data size
		with: data
		startingAt: 1.
	marks := ByteArray new: capacity.
	marks
		replaceFrom: 1
		to: mask size
		with: mask
		startingAt: 1.
	data := expanded.
	mask := marks
]

{ #category : 'writing' }
KSWriteBuffer >> skip: count [

	self reserve: self position + count.
	self position: self position + count
]

{ #category : 'writing' }
KSWriteBuffer >> source: bytes limit: size budget: allowance [

	source := bytes.
	limit := size.
	budget := allowance.
	size ifNotNil: [ self check: size ]
]

{ #category : 'writing' }
KSWriteBuffer >> startAtBit: offset low: consumed [

	self check: offset + 7 // 8.
	cursor := offset.
	low := consumed
]
