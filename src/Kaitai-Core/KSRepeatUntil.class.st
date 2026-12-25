"
I read a field until an expression is true: `repeat: until`. The value just read is `_` in it, and stays in the array.
"
Class {
	#name : 'KSRepeatUntil',
	#superclass : 'KSRepetition',
	#instVars : [
		'expression'
	],
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'visiting' }
KSRepeatUntil >> acceptGenerator: aGenerator field: aField [

	^ aGenerator visitRepeatUntil: aField
]

{ #category : 'checking' }
KSRepeatUntil >> checkIn: aScope naming: aString [

	aScope checkBoolean: expression
]

{ #category : 'accessing' }
KSRepeatUntil >> expression [

	^ expression
]

{ #category : 'initialization' }
KSRepeatUntil >> expression: anExpression [

	expression := anExpression
]

{ #category : 'accessing' }
KSRepeatUntil >> lastCondition [

	^ expression
]

{ #category : 'reading' }
KSRepeatUntil >> readElementsOf: aField in: aStruct from: aStream [

	| values index item isLast |
	values := aStruct ksValueOf: aField.
	index := 0.
	item := aStruct ksItem.
	[
		aStruct ksItem: (aField
				 readElement: index
				 to: values
				 in: aStruct
				 from: aStream).
		index := index + 1.
		isLast := expression evaluateIn: aStruct.
		aStruct ksItem: item.
		isLast ] whileFalse
]
