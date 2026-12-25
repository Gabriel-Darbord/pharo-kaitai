"
I tell the type of a value where the description cannot know it, for example behind a `switch-on`. I do not change the value.

	KSExpressionParser parse: 'body.as<header>.version'
"
Class {
	#name : 'KSCast',
	#superclass : 'KSExpression',
	#instVars : [
		'receiver',
		'typeName'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSCast class >> receiver: anExpression typeName: aTypeName [

	^ self new setReceiver: anExpression typeName: aTypeName
]

{ #category : 'visiting' }
KSCast >> acceptGenerator: aGenerator [

	^ aGenerator visitCast: self
]

{ #category : 'accessing' }
KSCast >> checkSelector [
	"Answer the message of KSOperators that checks my value, or nil when the value is of the right kind already."

	^ receiver type class = type class ifFalse: [ type castSelector ]
]

{ #category : 'resolving' }
KSCast >> computeTypeIn: aScope [

	| target |
	target := aScope typeNamed: typeName.
	receiver resolveIn: aScope castTo: target.
	^ target
]

{ #category : 'evaluating' }
KSCast >> evaluateIn: aStruct [

	| value |
	value := receiver evaluateIn: aStruct.
	^ self checkSelector ifNil: [ value ] ifNotNil: [ :selector | KSOperators perform: selector with: value ]
]

{ #category : 'accessing' }
KSCast >> receiver [

	^ receiver
]

{ #category : 'initialization' }
KSCast >> setReceiver: anExpression typeName: aTypeName [

	receiver := anExpression.
	typeName := aTypeName
]

{ #category : 'accessing' }
KSCast >> sizeInBits [

	^ receiver sizeInBits
]
