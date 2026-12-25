"
I am the place of a field in the data, in bits.

	span := struct ksSpanOf: 'width'.
	span firstByte.    ""the offset of its first byte""
	span lastByte.     ""the offset of its last byte""
	span elements      ""for a repeated field, one span for each element""
"
Class {
	#name : 'KSSpan',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'start',
		'stop',
		'stops'
	],
	#category : 'Kaitai-Core-Reading',
	#package : 'Kaitai-Core',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
KSSpan class >> on: aStream from: anInteger [
	"Answer the place of a field that starts at a bit of a KSStream. Its end is told later."

	^ self new setStream: aStream start: anInteger
]

{ #category : 'initialization' }
KSSpan >> addStop: anInteger [

	stops ifNil: [ stops := OrderedCollection new ].
	stops add: anInteger
]

{ #category : 'accessing' }
KSSpan >> data [
	"Answer the bytes that my offsets count in: those of the whole read, or what a `process` made of some."

	^ stream bytes
]

{ #category : 'accessing' }
KSSpan >> elements [
	"Answer a span for each element when I am the place of a repeated field."

	| from |
	stops ifNil: [ ^ #(  ) ].
	from := start.
	^ stops
		  collect: [ :each |
				  | span |
				  span := (self class on: stream from: from)
					          stop: each;
					          yourself.
				  from := each.
				  span ]
		  as: Array
]

{ #category : 'accessing' }
KSSpan >> firstByte [
	"Answer the offset of the byte with my first bit, from 0."

	^ start // 8
]

{ #category : 'testing' }
KSSpan >> isComplete [
	"Answer whether the read reached my end."

	^ stop isNotNil
]

{ #category : 'testing' }
KSSpan >> isEmpty [

	^ self stop = start
]

{ #category : 'testing' }
KSSpan >> isUnpacked [
	"Answer whether I am a place in bytes that a `process` made."

	^ stream isUnpacked
]

{ #category : 'accessing' }
KSSpan >> lastByte [
	"Answer the offset of the byte with my last bit. For an empty field it lies before #firstByte."

	^ self stop - 1 // 8
]

{ #category : 'accessing' }
KSSpan >> offsetOfStream [
	"Answer where the stream I was read from starts in #data. The position 0 of a description is there."

	^ stream offset - stream position
]

{ #category : 'printing' }
KSSpan >> printOn: aStream [

	super printOn: aStream.
	aStream << '('.
	aStream print: self firstByte.
	aStream << ' to '.
	aStream print: self lastByte.
	aStream << ')'
]

{ #category : 'initialization' }
KSSpan >> setStream: aStream start: anInteger [

	stream := aStream.
	start := anInteger
]

{ #category : 'accessing' }
KSSpan >> sizeInBits [

	^ self stop - start
]

{ #category : 'accessing' }
KSSpan >> start [
	"Answer the offset of my first bit in the bytes of my stream."

	^ start
]

{ #category : 'accessing' }
KSSpan >> stop [
	"Answer the offset behind my last bit. When the read broke off inside of me, that is as far as it is known."

	^ stop ifNil: [
			  (stops isNil or: [ stops isEmpty ])
				  ifTrue: [ start ]
				  ifFalse: [ stops last ] ]
]

{ #category : 'accessing' }
KSSpan >> stop: anInteger [

	stop := anInteger
]
