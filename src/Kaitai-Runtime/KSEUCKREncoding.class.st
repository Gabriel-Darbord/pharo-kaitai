"
I read and write KS X 1001. Hangul syllables outside the two-byte set use a filler and three jamo.
"
Class {
	#name : 'KSEUCKREncoding',
	#superclass : 'KSDoubleByteEncoding',
	#category : 'Kaitai-Runtime-Encodings',
	#package : 'Kaitai-Runtime',
	#tag : 'Encodings'
}

{ #category : 'testing' }
KSEUCKREncoding class >> handles: aCanonicalName [

	^ aCanonicalName = 'EUC-KR'
]

{ #category : 'tables' }
KSEUCKREncoding >> finals [
	"D4 means there is no final consonant."

	^ #[ 16rD4 16rA1 16rA2 16rA3 16rA4 16rA5 16rA6 16rA7 16rA9 16rAA 16rAB 16rAC 16rAD 16rAE 16rAF 16rB0 16rB1 16rB2 16rB4 16rB5
	     16rB6 16rB7 16rB8 16rBA 16rBB 16rBC 16rBD 16rBE ]
]

{ #category : 'initialization' }
KSEUCKREncoding >> initializePairs [
	"Drop the Windows extensions. A4 D4 introduces a syllable."

	(TextEncoding named: name) pairsDo: [ :lead :trail :code |
		(lead >= 16rA1 and: [ trail >= 16rA1 and: [ code ~= 16r3164 ] ]) ifTrue: [ self map: lead * 256 + trail to: code ] ]
]

{ #category : 'tables' }
KSEUCKREncoding >> initials [

	^ #[ 16rA1 16rA2 16rA4 16rA7 16rA8 16rA9 16rB1 16rB2 16rB3 16rB5 16rB6 16rB7 16rB8 16rB9 16rBA 16rBB 16rBC 16rBD 16rBE ]
]

{ #category : 'decoding' }
KSEUCKREncoding >> jamoFrom: input at: index [

	input next = 16rA4 ifFalse: [ ^ self failAt: index ].
	^ input next
]

{ #category : 'decoding' }
KSEUCKREncoding >> unmappedPair: pair from: input at: index [

	| initial vowel final |
	(pair = 16rA4D4 and: [ input size - input position >= 6 ]) ifFalse: [ ^ self failAt: index ].
	initial := self initials indexOf: (self jamoFrom: input at: index).
	vowel := (self jamoFrom: input at: index) - 16rBF.
	final := self finals indexOf: (self jamoFrom: input at: index).
	(initial = 0 or: [ final = 0 or: [ (vowel between: 0 and: 20) not ] ]) ifTrue: [ ^ self failAt: index ].
	^ (16rAC00 + (588 * (initial - 1)) + (vowel * 28) + final - 1) asCharacter
]

{ #category : 'encoding' }
KSEUCKREncoding >> writeUnmapped: code on: out [

	| syllable |
	code = 16r3164 ifTrue: [ ^ out nextPutAll: #[ 16rA4 16rD4 ] ].
	(code between: 16rAC00 and: 16rD7A3) ifFalse: [ ^ super writeUnmapped: code on: out ].
	syllable := code - 16rAC00.
	out
		nextPutAll: #[ 16rA4 16rD4 16rA4 ];
		nextPut: (self initials at: syllable // 588 + 1);
		nextPut: 16rA4;
		nextPut: syllable // 28 \\ 21 + 16rBF;
		nextPut: 16rA4;
		nextPut: (self finals at: syllable \\ 28 + 1)
]
