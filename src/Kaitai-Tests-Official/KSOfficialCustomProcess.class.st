"
I am the routine `my_custom_fx` of the official tests. My arguments are a key, a flag and some bytes that I do not use. I add the key to every byte, or subtract it when the flag is false.
"
Class {
	#name : 'KSOfficialCustomProcess',
	#superclass : 'KSProcess',
	#category : 'Kaitai-Tests-Official-Support',
	#package : 'Kaitai-Tests-Official',
	#tag : 'Support'
}

{ #category : 'accessing' }
KSOfficialCustomProcess class >> processName [

	^ 'my_custom_fx'
]

{ #category : 'processing' }
KSOfficialCustomProcess >> decode: aByteArray [

	| key |
	key := arguments second
		       ifTrue: [ arguments first ]
		       ifFalse: [ arguments first negated ].
	^ aByteArray collect: [ :each | each + key \\ 256 ]
]

{ #category : 'processing' }
KSOfficialCustomProcess >> encode: bytes [

	| key |
	key := arguments second
		       ifTrue: [ arguments first ]
		       ifFalse: [ arguments first negated ].
	^ bytes collect: [ :byte | byte - key \\ 256 ]
]
