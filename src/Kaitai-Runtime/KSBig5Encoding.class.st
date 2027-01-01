"
I implement Big5 as used by Kaitai's Python reader and writer, without the web extensions. See docs/encodings.md for the differences.
"
Class {
	#name : 'KSBig5Encoding',
	#superclass : 'KSDoubleByteEncoding',
	#category : 'Kaitai-Runtime-Encodings',
	#package : 'Kaitai-Runtime',
	#tag : 'Encodings'
}

{ #category : 'testing' }
KSBig5Encoding class >> handles: aCanonicalName [

	^ aCanonicalName = 'Big5'
]

{ #category : 'initialization' }
KSBig5Encoding >> includesPair: pair [

	^ (pair between: 16rA140 and: 16rF9D5) and: [
		  (pair between: 16rA3C0 and: 16rA3FE) not and: [ (pair between: 16rC6A1 and: 16rC8FE) not ] ]
]

{ #category : 'initialization' }
KSBig5Encoding >> initializePairs [

	(TextEncoding named: name) pairsDo: [ :lead :trail :code |
			| pair |
			pair := lead * 256 + trail.
			(self includesPair: pair) ifTrue: [ self map: pair to: code ] ].
	self
		mapSymbols;
		mapRows
]

{ #category : 'initialization' }
KSBig5Encoding >> mapRows [
	"Consecutive runs of kana, Cyrillic and numbered signs. Each run gives the first pair, last pair and first Unicode value."

	#( #( 16rC6A1 16rC6A1 16r30FE ) #( 16rC6A2 16rC6A3 16r309D ) #( 16rC6A4 16rC6A4 16r3005 ) #( 16rC6A5 16rC6F7 16r3041 )
	   #( 16rC6F8 16rC6FE 16r30A1 ) #( 16rC740 16rC77E 16r30A8 ) #( 16rC7A1 16rC7B0 16r30E7 ) #( 16rC7B1 16rC7B2 16r0414 )
	   #( 16rC7B3 16rC7B3 16r0401 ) #( 16rC7B4 16rC7BA 16r0416 ) #( 16rC7BB 16rC7CD 16r0423 ) #( 16rC7CE 16rC7CE 16r0451 )
	   #( 16rC7CF 16rC7E8 16r0436 ) #( 16rC7E9 16rC7F2 16r2460 ) #( 16rC7F3 16rC7FC 16r2474 ) ) do: [ :run |
		run first to: run second do: [ :pair | self map: pair to: run third + pair - run first ] ]
]

{ #category : 'initialization' }
KSBig5Encoding >> mapSymbols [
	"The eleven individual differences before the kana rows."

	#( 16rA145 16r2022 16rA14E 16rFF64 16rA1C2 16r203E 16rA1E3 16r223C 16rA1F2 16r2641 16rA1F3 16r2609 16rA241 16rFF0F 16rA242
	   16rFF3C 16rA244 16r00A5 16rA246 16r00A2 16rA247 16r00A3 ) pairsDo: [ :pair :code | self map: pair to: code ]
]
