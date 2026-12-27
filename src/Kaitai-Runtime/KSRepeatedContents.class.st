"
I represent the repetitions of a fixed byte string without expanding them. The count is evaluated when needed. The writer checks the shared budget before materializing the values.

	(KSRepeatedContents new bytes: #[65] count: [3]) size
"
Class {
	#name : 'KSRepeatedContents',
	#superclass : 'SequenceableCollection',
	#instVars : [
		'bytes',
		'count',
		'writtenSize'
	],
	#category : 'Kaitai-Runtime-Writing',
	#package : 'Kaitai-Runtime',
	#tag : 'Writing'
}

{ #category : 'accessing' }
KSRepeatedContents >> at: index [

	(index between: 1 and: self size) ifFalse: [ ^ self errorSubscriptBounds: index ].
	^ bytes copy
]

{ #category : 'accessing' }
KSRepeatedContents >> at: index put: anObject [

	self shouldNotImplement
]

{ #category : 'accessing' }
KSRepeatedContents >> bytes: aByteArray count: aBlock [

	bytes := aByteArray.
	count := aBlock
]

{ #category : 'accessing' }
KSRepeatedContents >> size [

	| n |
	writtenSize ifNotNil: [ ^ writtenSize ].
	n := count value.
	(n isInteger and: [ n between: 0 and: 1000000 ]) ifFalse: [ self error: 'invalid fixed contents count' ].
	^ n
]

{ #category : 'accessing' }
KSRepeatedContents >> writtenSize: anInteger [

	writtenSize := anInteger
]
