"
I read the numbers written in a description, on my class side. A decimal number becomes the float nearest to it.

	KSNumberText float: '1.5e3'    ""1500.0""
"
Class {
	#name : 'KSNumberText',
	#superclass : 'Object',
	#category : 'Kaitai-Core-Yaml',
	#package : 'Kaitai-Core',
	#tag : 'Yaml'
}

{ #category : 'reading' }
KSNumberText class >> float: aString [
	"Answer the float for a text of digits with a sign, a point and an exponent, all of them optional."

	| parts mantissa exponent digits point value |
	parts := aString asLowercase splitOn: $e.
	mantissa := parts first.
	exponent := parts size > 1
		            ifTrue: [ self integer: parts second ]
		            ifFalse: [ 0 ].
	point := mantissa indexOf: $..
	point > 0 ifTrue: [ exponent := exponent - (mantissa size - point) ].
	digits := self integer: (mantissa copyWithout: $.).
	(digits = 0 or: [ exponent + mantissa size < -400 ]) ifTrue: [ ^ 0.0 ].
	exponent > 400 ifTrue: [ ^ Float infinity * digits sign ].
	value := digits * (10 raisedTo: exponent).
	^ value asFloat
]

{ #category : 'reading' }
KSNumberText class >> integer: aString [
	"Answer the integer for decimal digits that may have a sign."

	| result |
	result := 0.
	aString do: [ :each | each isDigit ifTrue: [ result := result * 10 + each digitValue ] ].
	^ (aString beginsWith: '-')
		  ifTrue: [ 0 - result ]
		  ifFalse: [ result ]
]
