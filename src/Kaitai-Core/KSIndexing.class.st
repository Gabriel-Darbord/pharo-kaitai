"
I am an element of an array or of a byte array, counted from 0.

	KSExpressionParser parse: 'chunks[0]'
"
Class {
	#name : 'KSIndexing',
	#superclass : 'KSExpression',
	#instVars : [
		'receiver',
		'index'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSIndexing class >> receiver: anExpression index: anotherExpression [

	^ self new setReceiver: anExpression index: anotherExpression
]

{ #category : 'visiting' }
KSIndexing >> acceptGenerator: aGenerator [

	^ aGenerator visitIndexing: self
]

{ #category : 'resolving' }
KSIndexing >> computeTypeIn: aScope [

	| found |
	found := self
		         resolve: receiver
		         in: aScope
		         expecting: [ :each | each elementType isNotNil ]
		         named: 'array in front of `[`'.
	self
		resolve: index
		in: aScope
		expecting: [ :each | each isIntegerType ]
		named: 'integer as index'.
	^ found elementType
]

{ #category : 'evaluating' }
KSIndexing >> evaluateIn: aStruct [

	^ KSOperators elementOf: (receiver evaluateIn: aStruct) at: (index evaluateIn: aStruct)
]

{ #category : 'accessing' }
KSIndexing >> index [

	^ index
]

{ #category : 'accessing' }
KSIndexing >> receiver [

	^ receiver
]

{ #category : 'initialization' }
KSIndexing >> setReceiver: anExpression index: anotherExpression [

	receiver := anExpression.
	index := anotherExpression
]
