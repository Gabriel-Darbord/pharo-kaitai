"
I say that a value differs from the one its field must have, in `contents`, `valid: 5` or `valid/eq`. For `valid: 5` and a 6 in the data, #value answers 6 and #expected answers 5.
"
Class {
	#name : 'KSValidationNotEqualError',
	#superclass : 'KSValidationError',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'accessing' }
KSValidationNotEqualError >> rule [

	^ 'expected'
]
