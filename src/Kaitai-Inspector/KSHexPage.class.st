"
I show a part of some bytes as text, with 16 bytes on each line: the offset, the bytes in hexadecimal digits, and the characters they stand for in ASCII.

```smalltalk
| page |
page := KSHexPage on: bytes at: 0.
page text.
page offsetAt: 14.           ""the offset of the byte that the 14th character of the text belongs to""
page intervalsFrom: 2 to: 5    ""where these bytes are in the text""
```

A page has 4096 bytes, so that a large file is shown at once.
"
Class {
	#name : 'KSHexPage',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'start'
	],
	#category : 'Kaitai-Inspector',
	#package : 'Kaitai-Inspector'
}

{ #category : 'instance creation' }
KSHexPage class >> on: aByteArray at: anInteger [
	"Answer the page with the byte at an offset."

	^ self new setBytes: aByteArray start: anInteger // self size * self size
]

{ #category : 'accessing' }
KSHexPage class >> size [
	"Answer how many bytes a page has."

	^ 4096
]

{ #category : 'accessing' }
KSHexPage >> bytes [

	^ bytes
]

{ #category : 'accessing' }
KSHexPage >> end [
	"Answer the offset behind my last byte."

	^ start + self class size min: bytes size
]

{ #category : 'testing' }
KSHexPage >> includes: anOffset [

	^ anOffset >= start and: [ anOffset < self end ]
]

{ #category : 'accessing' }
KSHexPage >> indexOf: anOffset [
	"Answer the place of the first digit of a byte in my text."

	| index |
	index := anOffset - start.
	^ index // 16 * self lineSize + (index \\ 16 * 3) + 11
]

{ #category : 'accessing' }
KSHexPage >> intervalsFrom: aFirst to: aLast [
	"Answer the parts of my text for these bytes: for each line one with the digits and one with the characters."

	| from to |
	from := aFirst max: start.
	to := aLast min: self end - 1.
	from > to ifTrue: [ ^ #(  ) ].
	^ Array streamContents: [ :out |
			  from // 16 to: to // 16 do: [ :line |
					  | first last text |
					  first := from max: line * 16.
					  last := to min: line * 16 + 15.
					  text := line * 16 - start // 16 * self lineSize + 60.
					  out
						  nextPut: ((self indexOf: first) to: (self indexOf: last) + 1);
						  nextPut: (text + (first \\ 16) to: text + (last \\ 16)) ] ]
]

{ #category : 'testing' }
KSHexPage >> isFirst [

	^ start = 0
]

{ #category : 'testing' }
KSHexPage >> isLast [

	^ self end = bytes size
]

{ #category : 'layout' }
KSHexPage >> lineSize [
	"Answer how many characters a full line has: 8 digits and 2 spaces, 3 characters for each byte, a space, 1 character for each byte, and the line end."

	^ 76
]

{ #category : 'accessing' }
KSHexPage >> next [

	^ self class on: bytes at: start + self class size
]

{ #category : 'accessing' }
KSHexPage >> offsetAt: anIndex [
	"Answer the offset of the byte that a character of my text stands for, or nil when it stands for none."

	| column index |
	column := anIndex - 1 \\ self lineSize.
	index := (column between: 10 and: 57)
		         ifTrue: [ column - 10 // 3 ]
		         ifFalse: [
				         (column between: 59 and: 74) ifFalse: [ ^ nil ].
				         column - 59 ].
	index := anIndex - 1 // self lineSize * 16 + index + start.
	^ index < self end
		  ifTrue: [ index ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
KSHexPage >> previous [

	^ self class on: bytes at: start - self class size
]

{ #category : 'initialization' }
KSHexPage >> setBytes: aByteArray start: anInteger [

	bytes := aByteArray.
	start := anInteger
]

{ #category : 'accessing' }
KSHexPage >> start [
	"Answer the offset of my first byte."

	^ start
]

{ #category : 'layout' }
KSHexPage >> text [

	^ String streamContents: [ :out | start to: self end - 1 by: 16 do: [ :offset | self writeLine: offset on: out ] ]
]

{ #category : 'layout' }
KSHexPage >> writeLine: anOffset on: aStream [

	| line |
	line := bytes copyFrom: anOffset + 1 to: (anOffset + 16 min: bytes size).
	anOffset
		printOn: aStream
		base: 16
		length: 8
		padded: true.
	aStream << '  '.
	line do: [ :each |
			each
				printOn: aStream
				base: 16
				length: 2
				padded: true.
			aStream space ].
	aStream next: 16 - line size * 3 + 1 put: Character space.
	line do: [ :each |
			aStream nextPut: ((each between: 32 and: 126)
					 ifTrue: [ each asCharacter ]
					 ifFalse: [ $. ]) ].
	aStream cr
]
