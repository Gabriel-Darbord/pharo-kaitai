"
I say that a value is above the `valid/max` of its field. #expected answers that maximum.
"
Class {
	#name : 'KSValidationGreaterThanError',
	#superclass : 'KSValidationError',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'accessing' }
KSValidationGreaterThanError >> rule [

	^ 'expected at most'
]
