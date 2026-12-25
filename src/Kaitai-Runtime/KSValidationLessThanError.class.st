"
I say that a value is below the `valid/min` of its field. #expected answers that minimum.
"
Class {
	#name : 'KSValidationLessThanError',
	#superclass : 'KSValidationError',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'accessing' }
KSValidationLessThanError >> rule [

	^ 'expected at least'
]
