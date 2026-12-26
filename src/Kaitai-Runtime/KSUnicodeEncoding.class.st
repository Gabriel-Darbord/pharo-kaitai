"
I decode UTF-8, UTF-16 and UTF-32. I refuse what the Unicode standard refuses: overlong forms, lone surrogates and code points above 10FFFF. A byte order mark is a character like the others.

	KSEncoding decode: #[ 16r3D 16rD8 16r00 16rDE ] with: 'UTF-16LE'
"
Class {
	#name : 'KSUnicodeEncoding',
	#superclass : 'KSEncoding',
	#instVars : [
		'unitSize',
		'isBigEndian'
	],
	#category : 'Kaitai-Runtime-Encodings',
	#package : 'Kaitai-Runtime',
	#tag : 'Encodings'
}

{ #category : 'testing' }
KSUnicodeEncoding class >> handles: aCanonicalName [

	^ aCanonicalName beginsWith: 'UTF-'
]

{ #category : 'private' }
KSUnicodeEncoding >> characterFor: aCode at: index [

	((aCode between: 16rD800 and: 16rDFFF) or: [ aCode > 16r10FFFF ]) ifTrue: [ ^ self failAt: index ].
	^ Character value: aCode
]

{ #category : 'decoding' }
KSUnicodeEncoding >> decode: aByteArray [

	unitSize = 1 ifTrue: [ ^ self decodeBytes: aByteArray ].
	aByteArray size \\ unitSize = 0 ifFalse: [ ^ self failAt: aByteArray size ].
	^ unitSize = 2
		  ifTrue: [ self decodePairs: aByteArray ]
		  ifFalse: [ self decodeWords: aByteArray ]
]

{ #category : 'private' }
KSUnicodeEncoding >> decode: length bytesOf: aByteArray at: index [

	| code |
	index + length - 1 > aByteArray size ifTrue: [ ^ self failAt: index ].
	code := (aByteArray at: index) bitAnd: (16r7F bitShift: 0 - length).
	index + 1 to: index + length - 1 do: [ :each |
			| byte |
			byte := aByteArray at: each.
			(byte bitAnd: 16rC0) = 16r80 ifFalse: [ ^ self failAt: index ].
			code := (code bitShift: 6) + (byte bitAnd: 16r3F) ].
	code < (#( 0 16r80 16r800 16r10000 ) at: length) ifTrue: [ ^ self failAt: index ].
	^ self characterFor: code at: index
]

{ #category : 'private' }
KSUnicodeEncoding >> decodeBytes: aByteArray [
	"Decode UTF-8."

	| index size |
	(self isAscii: aByteArray) ifTrue: [ ^ self plain: aByteArray ].
	size := aByteArray size.
	index := 1.
	^ String streamContents: [ :out |
			  [ index <= size ] whileTrue: [
					  | byte |
					  byte := aByteArray at: index.
					  byte < 16r80
						  ifTrue: [
								  out nextPut: byte asCharacter.
								  index := index + 1 ]
						  ifFalse: [
								  | length |
								  length := self lengthFor: byte at: index.
								  out nextPut: (self decode: length bytesOf: aByteArray at: index).
								  index := index + length ] ] ]
]

{ #category : 'private' }
KSUnicodeEncoding >> decodePairs: aByteArray [
	"Decode UTF-16."

	| index size |
	index := 1.
	size := aByteArray size.
	^ String streamContents: [ :out |
			  [ index < size ] whileTrue: [
					  | code |
					  code := self unitOf: aByteArray at: index.
					  (code between: 16rD800 and: 16rDBFF)
						  ifTrue: [
								  | low |
								  index + 3 > size ifTrue: [ ^ self failAt: index ].
								  low := self unitOf: aByteArray at: index + 2.
								  (low between: 16rDC00 and: 16rDFFF) ifFalse: [ ^ self failAt: index ].
								  code := (code - 16rD800 bitShift: 10) + (low - 16rDC00) + 16r10000.
								  out nextPut: (Character value: code).
								  index := index + 4 ]
						  ifFalse: [
								  out nextPut: (self characterFor: code at: index).
								  index := index + 2 ] ] ]
]

{ #category : 'private' }
KSUnicodeEncoding >> decodeWords: aByteArray [
	"Decode UTF-32."

	^ String streamContents: [ :out |
			  1 to: aByteArray size by: 4 do: [ :index |
					  | first second |
					  first := self unitOf: aByteArray at: index.
					  second := self unitOf: aByteArray at: index + 2.
					  out nextPut: (self
							   characterFor: (isBigEndian
									    ifTrue: [ (first bitShift: 16) + second ]
									    ifFalse: [ (second bitShift: 16) + first ])
							   at: index) ] ]
]

{ #category : 'encoding' }
KSUnicodeEncoding >> encode: text [

	name = 'UTF-8' ifTrue: [ ^ text utf8Encoded ].
	^ ByteArray streamContents: [ :out |
			  text do: [ :char |
					  | code |
					  code := char asInteger.
					  (self unitSize = 2 and: [ code > 65535 ]) ifTrue: [
							  code := code - 65536.
							  self writeUnit: 16rD800 + (code bitShift: -10) on: out.
							  code := 16rDC00 + (code bitAnd: 1023) ].
					  self writeUnit: code on: out ] ]
]

{ #category : 'private' }
KSUnicodeEncoding >> lengthFor: aByte at: index [
	"Answer how many bytes the character that starts with aByte takes."

	(aByte between: 16rC2 and: 16rDF) ifTrue: [ ^ 2 ].
	(aByte between: 16rE0 and: 16rEF) ifTrue: [ ^ 3 ].
	(aByte between: 16rF0 and: 16rF4) ifTrue: [ ^ 4 ].
	^ self failAt: index
]

{ #category : 'initialization' }
KSUnicodeEncoding >> setName: aString [

	super setName: aString.
	unitSize := (aString copyFrom: 5 to: (aString size min: 6)) asInteger // 8.
	isBigEndian := aString endsWith: 'BE'
]

{ #category : 'private' }
KSUnicodeEncoding >> unitOf: aByteArray at: index [

	^ isBigEndian
		  ifTrue: [ ((aByteArray at: index) bitShift: 8) + (aByteArray at: index + 1) ]
		  ifFalse: [ ((aByteArray at: index + 1) bitShift: 8) + (aByteArray at: index) ]
]

{ #category : 'accessing' }
KSUnicodeEncoding >> unitSize [

	^ unitSize
]

{ #category : 'encoding' }
KSUnicodeEncoding >> writeUnit: code on: out [

	1 to: self unitSize do: [ :index |
			out nextPut: (code byteAt: ((name endsWith: 'LE')
						  ifTrue: [ index ]
						  ifFalse: [ self unitSize - index + 1 ])) ]
]
