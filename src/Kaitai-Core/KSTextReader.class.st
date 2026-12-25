"
I read texts: `str` and `strz`.
"
Class {
	#name : 'KSTextReader',
	#superclass : 'KSBytesReader',
	#instVars : [
		'encoding'
	],
	#category : 'Kaitai-Core-Readers',
	#package : 'Kaitai-Core',
	#tag : 'Readers'
}

{ #category : 'visiting' }
KSTextReader >> acceptGenerator: aGenerator [

	^ aGenerator visitTextReader: self
]

{ #category : 'accessing' }
KSTextReader >> encoding [

	^ encoding
]

{ #category : 'initialization' }
KSTextReader >> encoding: aString [

	encoding := aString
]

{ #category : 'reading' }
KSTextReader >> valueIn: aStruct from: aStream [

	^ KSEncoding decode: (super valueIn: aStruct from: aStream) with: encoding
]

{ #category : 'accessing' }
KSTextReader >> valueType [

	^ KSStringType new
]
