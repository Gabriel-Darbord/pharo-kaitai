"
I compare two values with `==`, `!=`, `<`, `<=`, `>` or `>=`.

	KSExpressionParser parse: 'version >= 2'
"
Class {
	#name : 'KSComparison',
	#superclass : 'KSBinary',
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'visiting' }
KSComparison >> acceptGenerator: aGenerator [

	^ aGenerator visitComparison: self
]

{ #category : 'resolving' }
KSComparison >> computeTypeIn: aScope [

	| leftType rightType |
	leftType := left resolveIn: aScope.
	rightType := right resolveIn: aScope.
	(leftType canCompare: rightType with: operator) ifFalse: [
			^ KSExpressionError signal: (String streamContents: [ :stream |
					   stream << '`' << operator << '` cannot compare ' << leftType label << ' with ' << rightType label ]) ].
	selector := operator = '=='
		            ifTrue: [ #= ]
		            ifFalse: [
				            operator = '!='
					            ifTrue: [ #'~=' ]
					            ifFalse: [ operator asSymbol ] ].
	^ KSBooleanType new
]

{ #category : 'evaluating' }
KSComparison >> evaluateIn: aStruct [

	| a b |
	a := left evaluateIn: aStruct.
	b := right evaluateIn: aStruct.
	^ self isByOrder
		  ifTrue: [ (KSOperators compare: a with: b) perform: selector with: 0 ]
		  ifFalse: [ a perform: selector with: b ]
]

{ #category : 'testing' }
KSComparison >> isByOrder [
	"Answer whether my values are texts or byte arrays and I ask which one comes first."

	^ left type isNumberType not and: [ (#( #= #'~=' ) includes: selector) not ]
]
