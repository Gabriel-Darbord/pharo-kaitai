"
I am a text with expressions between braces. My parts are expressions; the text between them is a KSLiteral.

	KSExpressionParser parse: 'f""chunk {index}""'
"
Class {
	#name : 'KSInterpolation',
	#superclass : 'KSExpression',
	#instVars : [
		'parts'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
KSInterpolation class >> parts: anArray [

	^ self new setParts: anArray
]

{ #category : 'visiting' }
KSInterpolation >> acceptGenerator: aGenerator [

	^ aGenerator visitInterpolation: self
]

{ #category : 'resolving' }
KSInterpolation >> computeTypeIn: aScope [

	parts do: [ :each |
			self
				resolve: each
				in: aScope
				expecting: [ :found | found isStringType or: [ found isIntegerType ] ]
				named: 'text or integer between braces' ].
	^ KSStringType new
]

{ #category : 'evaluating' }
KSInterpolation >> evaluateIn: aStruct [

	^ KSOperators join: (parts collect: [ :each | each evaluateIn: aStruct ])
]

{ #category : 'accessing' }
KSInterpolation >> parts [

	^ parts
]

{ #category : 'initialization' }
KSInterpolation >> setParts: anArray [

	parts := anArray
]
