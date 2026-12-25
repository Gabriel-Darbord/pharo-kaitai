"
I am a real file with random damage. A reader must answer a result or a KSReadError for me, never another error, and it must end.

My number is the seed of all that is random in me, so a file that shows a fault can be made again:

```smalltalk
(KSDamagedFile number: 1234 from: KSDamagedFile sources) problemWhenInterpreted
```

I choose a file, then change some bytes, cut the end off, take a part away, or put a part in twice. After the read I ask for the instances too, up to 2,000 values.
"
Class {
	#name : 'KSDamagedFile',
	#superclass : 'Object',
	#instVars : [
		'number',
		'random',
		'file',
		'bytes'
	],
	#category : 'Kaitai-Conformance-Files',
	#package : 'Kaitai-Conformance',
	#tag : 'Files'
}

{ #category : 'instance creation' }
KSDamagedFile class >> number: anInteger from: files [

	^ self new setNumber: anInteger from: files
]

{ #category : 'instance creation' }
KSDamagedFile class >> sources [
	"Answer the real files that are small enough to read thousands of times."

	^ KSRealFile all select: [ :each | each file size <= 65536 ]
]

{ #category : 'accessing' }
KSDamagedFile >> bytes [

	^ bytes
]

{ #category : 'damaging' }
KSDamagedFile >> changeBytes [
	"Half of the changes are in the first bytes, where the sizes and the offsets often are."

	| limit |
	bytes ifEmpty: [ ^ self ].
	limit := (random nextInteger: 2) = 1
		         ifTrue: [ bytes size min: 256 ]
		         ifFalse: [ bytes size ].
	(random nextInteger: 8) timesRepeat: [
			bytes
				at: (random nextInteger: limit)
				put: (#( 0 1 127 128 255 ) at: (random nextInteger: 10) ifAbsent: [ (random nextInteger: 256) - 1 ]) ]
]

{ #category : 'damaging' }
KSDamagedFile >> cutEnd [

	bytes := bytes first: (random nextInteger: bytes size + 1) - 1
]

{ #category : 'accessing' }
KSDamagedFile >> file [

	^ file
]

{ #category : 'accessing' }
KSDamagedFile >> maximumDuration [
	"No file takes a second on an idle computer. The rest is for a busy one."

	^ 60 seconds
]

{ #category : 'accessing' }
KSDamagedFile >> maximumMemory [
	"The files have at most 64 KB. The virtual machine takes its memory in steps of several megabytes."

	^ 256 * 1024 * 1024
]

{ #category : 'damaging' }
KSDamagedFile >> partDo: aBlock [
	"Give aBlock the first and the last index of a part of my bytes."

	| first |
	bytes ifEmpty: [ ^ self ].
	first := random nextInteger: bytes size.
	aBlock value: first value: (first + (random nextInteger: 64) - 1 min: bytes size)
]

{ #category : 'printing' }
KSDamagedFile >> printOn: aStream [

	aStream << 'damaged file '.
	aStream print: number.
	aStream << ', from '.
	aStream print: file
]

{ #category : 'checking' }
KSDamagedFile >> problemWhenReadBy: aBlock [
	"aBlock reads bytes. Answer nil when it gives a result or an error of the library, otherwise a text."

	| memory |
	memory := Smalltalk vm memorySize.
	[
		[
			KSValueDump new
				maximumNumberOfLines: 2000;
				textOfRead: [ aBlock value: bytes ] ] valueWithin: self maximumDuration onTimeout: [ ^ self textOf: 'takes too long' ] ]
		on: Error , OutOfMemory
		do: [ :error | ^ self textOf: error printString ].
	^ Smalltalk vm memorySize - memory > self maximumMemory ifTrue: [ self textOf: 'takes too much memory' ]
]

{ #category : 'damaging' }
KSDamagedFile >> removePart [

	self partDo: [ :first :last | bytes := (bytes first: first - 1) , (bytes allButFirst: last) ]
]

{ #category : 'damaging' }
KSDamagedFile >> repeatPart [

	self partDo: [ :first :last | bytes := (bytes first: last) , (bytes allButFirst: first - 1) ]
]

{ #category : 'initialization' }
KSDamagedFile >> setNumber: anInteger from: files [

	number := anInteger.
	random := Random seed: anInteger.
	file := files at: (random nextInteger: files size).
	bytes := file file binaryReadStreamDo: [ :in | in upToEnd ].
	(random nextInteger: 3) timesRepeat: [
		self perform: (#( #changeBytes #cutEnd #removePart #repeatPart ) at: (random nextInteger: 4)) ]
]

{ #category : 'checking' }
KSDamagedFile >> textOf: aProblem [

	^ String streamContents: [ :out |
			  out print: self.
			  out << ': ' << aProblem ]
]
