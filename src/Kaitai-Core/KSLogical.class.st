"
I am `and` or `or`. The right side is only evaluated when the left one does not decide.

	KSExpressionParser parse: 'has_name and len > 0'
"
Class {
	#name : 'KSLogical',
	#superclass : 'KSBinary',
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'visiting' }
KSLogical >> acceptGenerator: aGenerator [

	^ aGenerator visitLogical: self
]

{ #category : 'resolving' }
KSLogical >> computeTypeIn: aScope [

	{
		left.
		right } do: [ :side |
			self
				resolve: side
				in: aScope
				expecting: [ :each | each isBooleanType ]
				named: (String streamContents: [ :stream | stream << 'boolean on both sides of `' << operator << '`' ]) ].
	^ KSBooleanType new
]

{ #category : 'evaluating' }
KSLogical >> evaluateIn: aStruct [

	^ operator = 'and'
		  ifTrue: [ (left evaluateIn: aStruct) and: [ right evaluateIn: aStruct ] ]
		  ifFalse: [ (left evaluateIn: aStruct) or: [ right evaluateIn: aStruct ] ]
]
