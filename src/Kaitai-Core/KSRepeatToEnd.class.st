"
I read a field until its stream is at the end: `repeat: eos`.
"
Class {
	#name : 'KSRepeatToEnd',
	#superclass : 'KSRepetition',
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'visiting' }
KSRepeatToEnd >> acceptGenerator: aGenerator field: aField [

	^ aGenerator visitRepeatToEnd: aField
]

{ #category : 'reading' }
KSRepeatToEnd >> readElementsOf: aField in: aStruct from: aStream [

	| values index |
	values := aStruct ksValueOf: aField.
	index := 0.
	[ aStream atEnd ] whileFalse: [
			aField
				readElement: index
				to: values
				in: aStruct
				from: aStream.
			index := index + 1 ]
]
