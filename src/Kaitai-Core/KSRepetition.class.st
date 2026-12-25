"
I say how often a field is read. My subclasses stand for `repeat: eos`, `repeat: expr` and `repeat: until`.
"
Class {
	#name : 'KSRepetition',
	#superclass : 'Object',
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'visiting' }
KSRepetition >> acceptGenerator: aGenerator field: aField [
	"Answer the source that starts the repetition of aField."

	^ self subclassResponsibility
]

{ #category : 'checking' }
KSRepetition >> checkIn: aScope naming: aString [
	"Check my expression. A field that only counts my elements should be named aString."

	
]

{ #category : 'accessing' }
KSRepetition >> constantCount [
	"Answer how many elements I always read, or nil when the data decides it."

	^ nil
]

{ #category : 'accessing' }
KSRepetition >> lastCondition [
	"Answer the expression that is true for the last element, or nil."

	^ nil
]

{ #category : 'reading' }
KSRepetition >> readElementsOf: aField in: aStruct from: aStream [

	self subclassResponsibility
]
