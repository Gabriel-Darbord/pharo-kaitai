"
I say that the expression of `valid/expr` is false for a value. #expected answers the text of the expression.
"
Class {
	#name : 'KSValidationExpressionError',
	#superclass : 'KSValidationError',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'accessing' }
KSValidationExpressionError >> rule [

	^ 'expected a value for which this is true:'
]
