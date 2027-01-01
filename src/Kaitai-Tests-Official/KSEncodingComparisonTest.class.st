"
I compare both Pharo paths with the Python fields made by scripts/fetch-writer.sh. A rejected input has only its hex bytes. The other lines add the text in UTF-8 and the bytes written by Python.
"
Class {
	#name : 'KSEncodingComparisonTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests-Official-Writing',
	#package : 'Kaitai-Tests-Official',
	#tag : 'Writing'
}

{ #category : 'running' }
KSEncodingComparisonTest >> check: row bytes: bytes as: type [

	| record |
	record := type newStruct.
	row size = 1 ifTrue: [ ^ self should: [ record ksReadFrom: (KSStream on: bytes) ] raise: KSEncodingError description: row first ].
	record ksReadFrom: (KSStream on: bytes).
	self assert: (record at: 'text') utf8Encoded hex = row second description: [ 'Wrong text for ' , row first ].
	self assert: record ksBytes hex = row third description: [ 'Wrong output for ' , row first ]
]

{ #category : 'running' }
KSEncodingComparisonTest >> compare: name count: expected [

	| directory description generated count |
	directory := KSReferences directory / 'writer' / 'encodings'.
	description := KSDescription fromFile: directory / (name , '.ksy').
	generated := KSClassGenerator new
		             packageName: 'Kaitai-Scratch-Encodings';
		             prefix: 'KSCoding';
		             generate: description.
	count := 0.
	[
		directory / (name , '.txt') readStreamDo: [ :stream |
				[ stream atEnd ] whileFalse: [
						| row bytes |
						row := stream nextLine substrings.
						bytes := ByteArray readHexFrom: row first.
						self check: row bytes: bytes as: description type.
						self check: row bytes: bytes as: generated.
						count := count + 1 ] ] ] ensure: [ generated package removeFromSystem ].
	self assert: count equals: expected
]

{ #category : 'accessing' }
KSEncodingComparisonTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'tests' }
KSEncodingComparisonTest >> testBig5 [

	self compare: 'big5' count: 65792
]

{ #category : 'tests' }
KSEncodingComparisonTest >> testEUCKR [

	self compare: 'euckr' count: 65792 + 8822
]
