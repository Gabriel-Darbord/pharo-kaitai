"
I say that the data is too short: how many bytes were requested, and how many were available.

	[ (KSStream on: #[ 1 2 ]) readU4be ]
		on: KSEndOfStreamError
		do: [ :error | error requested -> error available ]    ""4 -> 2""
"
Class {
	#name : 'KSEndOfStreamError',
	#superclass : 'KSReadError',
	#instVars : [
		'requested',
		'available'
	],
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'accessing' }
KSEndOfStreamError >> available [

	^ available
]

{ #category : 'accessing' }
KSEndOfStreamError >> problem [

	^ String streamContents: [ :stream |
		  stream << 'the data is too short: ' << requested printString << ' bytes requested, ' << available printString << ' available' ]
]

{ #category : 'accessing' }
KSEndOfStreamError >> requested [

	^ requested
]

{ #category : 'initialization' }
KSEndOfStreamError >> requested: aNumber available: anotherNumber [

	requested := aNumber.
	available := anotherNumber
]
