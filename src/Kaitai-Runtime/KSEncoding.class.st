"
I decode the bytes of a text. Bytes that are not valid in the encoding are an error, never a replacement character.

	KSEncoding decode: #[ 16rC3 16rA9 ] with: 'UTF-8'    ""'é'""

I am abstract: every subclass knows one family of encodings. The names are those of the style guide of Kaitai Struct, in any case, and their usual other names.
"
Class {
	#name : 'KSEncoding',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#classVars : [
		'Encodings',
		'Names'
	],
	#category : 'Kaitai-Runtime-Encodings',
	#package : 'Kaitai-Runtime',
	#tag : 'Encodings'
}

{ #category : 'accessing' }
KSEncoding class >> canonicalNameOf: aName [
	"Answer the name of an encoding as the style guide of Kaitai Struct writes it, or nil when that guide does not know it."

	Names ifNil: [ Names := self newNames ].
	^ Names at: (self foldName: aName) ifAbsent: [ nil ]
]

{ #category : 'private' }
KSEncoding class >> create: aName [
	"Answer a new encoding for a canonical name. An encoding with a name but without a decoder is unknown too."

	^ (self allSubclasses detect: [ :each | each handles: aName ] ifNone: [ ^ KSUnknownEncodingError signalFor: aName ]) new
		  setName: aName
]

{ #category : 'decoding' }
KSEncoding class >> decode: aByteArray with: anEncodingName [
	"Answer the text of some bytes."

	^ (self named: anEncodingName) decode: aByteArray
]

{ #category : 'private' }
KSEncoding class >> foldName: aName [

	^ aName asLowercase reject: [ :each | '-_ ' includes: each ]
]

{ #category : 'testing' }
KSEncoding class >> handles: aCanonicalName [

	^ false
]

{ #category : 'testing' }
KSEncoding class >> includes: aName [
	"Answer whether I can decode an encoding with this name."

	| canonical |
	canonical := self canonicalNameOf: aName.
	^ canonical isNotNil and: [ self allSubclasses anySatisfy: [ :each | each handles: canonical ] ]
]

{ #category : 'accessing' }
KSEncoding class >> named: aName [
	"Cache each spelling but share the tables for all names of an encoding."

	Encodings ifNil: [ Encodings := Dictionary new ].
	^ Encodings at: aName ifAbsentPut: [
			  | canonical |
			  canonical := (self canonicalNameOf: aName) ifNil: [ ^ KSUnknownEncodingError signalFor: aName ].
			  canonical = aName
				  ifTrue: [ self create: canonical ]
				  ifFalse: [ self named: canonical ] ]
]

{ #category : 'private' }
KSEncoding class >> newNames [

	| names |
	names := Dictionary new.
	#( 'ASCII' 'UTF-8' 'UTF-16BE' 'UTF-16LE' 'UTF-32BE' 'UTF-32LE' 'IBM437' 'IBM866' 'Shift_JIS' 'Big5' 'EUC-KR' ) do: [ :each |
		names at: (self foldName: each) put: each ].
	((1 to: 16) copyWithout: 12) do: [ :part |
		#( 'iso8859' '8859' ) do: [ :prefix | names at: prefix , part printString put: 'ISO-8859-' , part printString ] ].
	1250 to: 1258 do: [ :page |
	#( 'windows' 'cp' ) do: [ :prefix | names at: prefix , page printString put: 'windows-' , page printString ] ].
	#( 'usascii' 'ASCII' 'latin1' 'ISO-8859-1' 'l1' 'ISO-8859-1' 'cp819' 'ISO-8859-1' 'cp437' 'IBM437' '437' 'IBM437' 'cp866' 'IBM866'
	   '866' 'IBM866' 'sjis' 'Shift_JIS' ) pairsDo: [ :alias :standard | names at: alias put: standard ].
	^ names
]

{ #category : 'class initialization' }
KSEncoding class >> reset [
	"Forget the encodings made so far."

	<script>
	Encodings := nil.
	Names := nil
]

{ #category : 'decoding' }
KSEncoding >> decode: aByteArray [

	^ self subclassResponsibility
]

{ #category : 'encoding' }
KSEncoding >> encode: text [

	^ self subclassResponsibility
]

{ #category : 'private' }
KSEncoding >> failAt: anInteger [

	^ KSEncodingError signal:
		  (String streamContents: [ :stream | stream << 'the text is not valid ' << name << ' at its byte ' << anInteger printString ])
]

{ #category : 'private' }
KSEncoding >> isAscii: aByteArray [

	1 to: aByteArray size do: [ :index | (aByteArray at: index) > 127 ifTrue: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
KSEncoding >> name [

	^ name
]

{ #category : 'private' }
KSEncoding >> plain: aByteArray [
	"Answer the text in which every byte is a code point."

	^ (String new: aByteArray size)
		  replaceFrom: 1
		  to: aByteArray size
		  with: aByteArray
		  startingAt: 1;
		  yourself
]

{ #category : 'initialization' }
KSEncoding >> setName: aString [

	name := aString
]

{ #category : 'accessing' }
KSEncoding >> unitSize [
	"Answer how many bytes a terminator takes."

	^ 1
]
