"
I am the type of a value that can be of several types, as behind a `switch-on` that reads numbers in one case and structures in another. A cast is needed to use it.

	KSIntegerType new combinedWith: KSStringType new    ""a KSAnyType""
"
Class {
	#name : 'KSAnyType',
	#superclass : 'KSType',
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'comparing' }
KSAnyType >> accepts: aType [

	^ true
]

{ #category : 'combining' }
KSAnyType >> combinedWith: aType [

	^ self
]

{ #category : 'testing' }
KSAnyType >> isAnyType [

	^ true
]

{ #category : 'accessing' }
KSAnyType >> label [

	^ 'value of an unknown type'
]
