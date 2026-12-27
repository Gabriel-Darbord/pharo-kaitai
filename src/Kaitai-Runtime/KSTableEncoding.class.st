"
I decode encodings with one byte for each character. My table has 256 entries: the code point of every byte, or nil for a byte that has none.

	KSEncoding decode: #[ 16rB0 16rDB ] with: 'IBM437'    ""'░█'""
"
Class {
	#name : 'KSTableEncoding',
	#superclass : 'KSEncoding',
	#instVars : [
		'table'
	],
	#category : 'Kaitai-Runtime-Encodings',
	#package : 'Kaitai-Runtime',
	#tag : 'Encodings'
}

{ #category : 'testing' }
KSTableEncoding class >> handles: aCanonicalName [

	^ #( 'ASCII' 'IBM437' 'IBM866' ) , #( 'ISO-8859-' 'windows-' ) anySatisfy: [ :each | aCanonicalName beginsWith: each ]
]

{ #category : 'tables' }
KSTableEncoding class >> tableFor: aCanonicalName [
	"Answer the code points of the 256 bytes. Pharo has the tables of most encodings, but not of IBM437, and it leaves out or replaces the control codes of the ISO ones."

	aCanonicalName = 'ASCII' ifTrue: [ ^ (0 to: 127) asArray , (Array new: 128) ].
	aCanonicalName = 'ISO-8859-1' ifTrue: [ ^ (0 to: 255) asArray ].
	aCanonicalName = 'IBM437' ifTrue: [ ^ (0 to: 127) asArray , self upperHalfOfIBM437 ].
	^ self tableFrom: (ZnByteEncoder newForEncoding: aCanonicalName asLowercase) keepingControls: (aCanonicalName beginsWith: 'ISO')
]

{ #category : 'tables' }
KSTableEncoding class >> tableFrom: anEncoder keepingControls: aBoolean [

	^ (0 to: 255) collect: [ :byte |
			  (byte < 128 or: [ aBoolean and: [ byte < 160 ] ])
				  ifTrue: [ byte ]
				  ifFalse: [
						  [ (anEncoder decodeBytes: { byte } asByteArray) first asInteger ]
							  on: Error
							  do: [ nil ] ] ]
]

{ #category : 'tables' }
KSTableEncoding class >> upperHalfOfIBM437 [

	^ #( 199 252 233 226 228 224 229 231 234 235 232 239 238 236 196 197 201 230 198 244 246 242 251 249 255 214 220 162 163 165 8359
	     402 225 237 243 250 241 209 170 186 191 8976 172 189 188 161 171 187 9617 9618 9619 9474 9508 9569 9570 9558 9557 9571 9553
	     9559 9565 9564 9563 9488 9492 9524 9516 9500 9472 9532 9566 9567 9562 9556 9577 9574 9568 9552 9580 9575 9576 9572 9573 9561
	     9560 9554 9555 9579 9578 9496 9484 9608 9604 9612 9616 9600 945 223 915 960 931 963 181 964 934 920 937 948 8734 966 949 8745
	     8801 177 8805 8804 8992 8993 247 8776 176 8729 183 8730 8319 178 9632 160 )
]

{ #category : 'decoding' }
KSTableEncoding >> decode: aByteArray [

	(self isAscii: aByteArray) ifTrue: [ ^ self plain: aByteArray ].
	^ String streamContents: [ :out |
		  aByteArray withIndexDo: [ :byte :index |
			  out nextPut: (Character value: ((table at: byte + 1) ifNil: [ ^ self failAt: index ])) ] ]
]

{ #category : 'encoding' }
KSTableEncoding >> encode: text [

	^ text
		  collect: [ :char |
				  | index |
				  index := table indexOf: char asInteger.
				  index = 0 ifTrue: [ self error: 'unrepresentable character in ' , name ].
				  index - 1 ]
		  as: ByteArray
]

{ #category : 'initialization' }
KSTableEncoding >> setName: aString [

	super setName: aString.
	table := self class tableFor: aString
]
