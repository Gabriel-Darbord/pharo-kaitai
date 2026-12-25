"
I run the official tests of Kaitai Struct with the interpreter of descriptions.
"
Class {
	#name : 'KSOfficialInterpreterTest',
	#superclass : 'KSOfficialTest',
	#category : 'Kaitai-Tests-Official',
	#package : 'Kaitai-Tests-Official'
}

{ #category : 'testing' }
KSOfficialInterpreterTest class >> shouldInheritSelectors [

	^ true
]

{ #category : 'reading' }
KSOfficialInterpreterTest >> structFrom: aStream [

	^ description readStream: aStream
]
