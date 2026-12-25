"
I say that the data ended before the terminator of a field was found. A field with `eos-error: false` never raises me.

	(KSStream on: 'abc' asByteArray) readBytesUpTo: #[ 0 ] include: false consume: true eosError: true
"
Class {
	#name : 'KSNoTerminatorError',
	#superclass : 'KSEndOfStreamError',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'accessing' }
KSNoTerminatorError >> problem [

	^ 'the data ended before the terminator of the field'
]
