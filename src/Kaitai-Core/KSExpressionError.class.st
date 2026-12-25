"
I say what is wrong with an expression of a description. The loader turns me into a KSProblem that knows the path in the file.

	[ KSExpressionParser parse: '1 +' ] on: KSExpressionError do: [ :error | error problem ]
"
Class {
	#name : 'KSExpressionError',
	#superclass : 'KSError',
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
KSExpressionError >> problem [

	^ messageText
]
