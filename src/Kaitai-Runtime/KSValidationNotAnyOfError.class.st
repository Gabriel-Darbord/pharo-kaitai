"
I say that a value is none of those in `valid/any-of`. #expected answers an array of them.
"
Class {
	#name : 'KSValidationNotAnyOfError',
	#superclass : 'KSValidationError',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'accessing' }
KSValidationNotAnyOfError >> rule [

	^ 'expected any of'
]
