"
I read byte arrays: as many bytes as my frame says, transformed by my process.
"
Class {
	#name : 'KSBytesReader',
	#superclass : 'KSReader',
	#instVars : [
		'frame',
		'process'
	],
	#category : 'Kaitai-Core-Readers',
	#package : 'Kaitai-Core',
	#tag : 'Readers'
}

{ #category : 'visiting' }
KSBytesReader >> acceptGenerator: aGenerator [

	^ aGenerator visitBytesReader: self
]

{ #category : 'checking' }
KSBytesReader >> checkIn: aScope naming: aString [

	frame checkIn: aScope naming: aString.
	process ifNotNil: [ process checkIn: aScope ]
]

{ #category : 'accessing' }
KSBytesReader >> frame [

	^ frame
]

{ #category : 'initialization' }
KSBytesReader >> frame: aFrame process: aProcessCall [

	frame := aFrame.
	process := aProcessCall
]

{ #category : 'accessing' }
KSBytesReader >> process [

	^ process
]

{ #category : 'accessing' }
KSBytesReader >> sizeInBits [

	^ frame sizeInBits
]

{ #category : 'reading' }
KSBytesReader >> valueIn: aStruct from: aStream [

	| bytes |
	bytes := frame bytesIn: aStruct from: aStream.
	^ process ifNil: [ bytes ] ifNotNil: [ process bytesFrom: bytes in: aStruct ]
]

{ #category : 'accessing' }
KSBytesReader >> valueType [

	^ KSBytesType new
]
