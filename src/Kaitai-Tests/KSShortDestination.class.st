"
I accept only the first byte to simulate a short stream write.

	KSShortDestination new nextPutAll: #[1 2]
"
Class {
	#name : 'KSShortDestination',
	#superclass : 'Object',
	#instVars : [
		'written'
	],
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'writing' }
KSShortDestination >> nextPutAll: bytes [

	written := bytes size min: 1.
	^ bytes first: 1
]

{ #category : 'writing' }
KSShortDestination >> position [

	^ written ifNil: [ 0 ]
]
