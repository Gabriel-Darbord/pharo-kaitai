"
I read a field as often as an expression says: `repeat: expr`.
"
Class {
	#name : 'KSRepeatCount',
	#superclass : 'KSRepetition',
	#instVars : [
		'expression'
	],
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'visiting' }
KSRepeatCount >> acceptGenerator: aGenerator field: aField [

	^ aGenerator visitRepeatCount: aField
]

{ #category : 'checking' }
KSRepeatCount >> checkIn: aScope naming: aString [

	aScope checkInteger: expression naming: aString
]

{ #category : 'accessing' }
KSRepeatCount >> constantCount [

	^ expression constantValue
]

{ #category : 'accessing' }
KSRepeatCount >> expression [

	^ expression
]

{ #category : 'initialization' }
KSRepeatCount >> expression: anExpression [

	expression := anExpression
]

{ #category : 'reading' }
KSRepeatCount >> readElementsOf: aField in: aStruct from: aStream [

	| values |
	values := aStruct ksValueOf: aField.
	0 to: (KSOperators present: (expression evaluateIn: aStruct)) - 1 do: [ :index |
			aField
				readElement: index
				to: values
				in: aStruct
				from: aStream ]
]
