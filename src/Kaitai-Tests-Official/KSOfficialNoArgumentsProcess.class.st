"
I am the routine `custom_fx_no_args` of the official tests. I put an underscore before the bytes and one after them.
"
Class {
	#name : 'KSOfficialNoArgumentsProcess',
	#superclass : 'KSProcess',
	#category : 'Kaitai-Tests-Official-Support',
	#package : 'Kaitai-Tests-Official',
	#tag : 'Support'
}

{ #category : 'accessing' }
KSOfficialNoArgumentsProcess class >> processName [

	^ 'custom_fx_no_args'
]

{ #category : 'processing' }
KSOfficialNoArgumentsProcess >> decode: aByteArray [

	^ '_' asByteArray , aByteArray , '_' asByteArray
]

{ #category : 'processing' }
KSOfficialNoArgumentsProcess >> encode: bytes [

	^ bytes allButFirst allButLast
]
