"
I am one case of a `switch-on`: the value it compares with, nil for `_`, and the reader for it.
"
Class {
	#name : 'KSSwitchCase',
	#superclass : 'Object',
	#instVars : [
		'expression',
		'reader'
	],
	#category : 'Kaitai-Core-Readers',
	#package : 'Kaitai-Core',
	#tag : 'Readers'
}

{ #category : 'instance creation' }
KSSwitchCase class >> expression: anExpression reader: aReader [

	^ self new setExpression: anExpression reader: aReader
]

{ #category : 'accessing' }
KSSwitchCase >> expression [

	^ expression
]

{ #category : 'accessing' }
KSSwitchCase >> reader [

	^ reader
]

{ #category : 'initialization' }
KSSwitchCase >> setExpression: anExpression reader: aReader [

	expression := anExpression.
	reader := aReader
]
