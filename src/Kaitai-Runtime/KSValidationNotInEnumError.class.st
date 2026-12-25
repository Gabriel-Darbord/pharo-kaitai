"
I say that an integer is no member of its enumeration, although `valid/in-enum` demands one. #expected answers the KSEnum.
"
Class {
	#name : 'KSValidationNotInEnumError',
	#superclass : 'KSValidationError',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'accessing' }
KSValidationNotInEnumError >> rule [

	^ 'expected a member of'
]
