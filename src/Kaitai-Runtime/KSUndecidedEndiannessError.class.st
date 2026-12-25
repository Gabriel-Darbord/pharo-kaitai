"
I say that no case of a calculated byte order, `meta/endian/switch-on`, matches the data, so that the integers of the structure cannot be read.
"
Class {
	#name : 'KSUndecidedEndiannessError',
	#superclass : 'KSReadError',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'accessing' }
KSUndecidedEndiannessError >> problem [

	^ 'no case of the byte order matches the data'
]
