"
I am the superclass of the tests that KSOfficialTestGenerator makes from the official tests of Kaitai Struct. I read a file with a description, and compare values with the ones a specification expects.

Both sides of a comparison are expressions of the Kaitai Struct language, as in the specifications. A subclass decides how the file is read: see `structFor:from:`.

```smalltalk
self read: 'expr_0' from: 'str_encodings.bin'.
self value: 'must_be_f7' is: '0xf7'
```
"
Class {
	#name : 'KSOfficialCase',
	#superclass : 'TestCase',
	#instVars : [
		'struct',
		'description'
	],
	#category : 'Kaitai-Conformance-Official',
	#package : 'Kaitai-Conformance',
	#tag : 'Official'
}

{ #category : 'private' }
KSOfficialCase >> assert: aFloat closeTo: aNumber [
	"The specifications write the decimal digits of a number that was stored with 24 bits. The tests that the project makes from them compare six decimals too."

	self
		assert: (aFloat - aNumber) abs < 0.0000005
		description: [ String streamContents: [ :stream | stream << aFloat printString << ' is not ' << aNumber printString ] ]
]

{ #category : 'private' }
KSOfficialCase >> expected: aString [
	"An empty array has no type, so the language wants a cast there and the specifications have none."

	^ aString = '[]'
		  ifTrue: [ #(  ) ]
		  ifFalse: [ description evaluate: aString in: struct ]
]

{ #category : 'reading' }
KSOfficialCase >> load: aName [
	"Load the description of an official test."

	description := KSDescription fromFile: (KSReferences format: aName) importPaths: KSReferences importPaths
]

{ #category : 'private' }
KSOfficialCase >> plain: aValue [
	"The language writes small numbers in brackets for bytes and for an array alike."

	^ (aValue isCollection and: [ aValue isString not ])
		  ifTrue: [ aValue asArray ]
		  ifFalse: [ aValue ]
]

{ #category : 'reading' }
KSOfficialCase >> read: aName from: aFileName [
	"Read a file of the official tests with one of their descriptions."

	self load: aName.
	struct := self structFrom: (KSStream onFile: (KSReferences data: aFileName))
]

{ #category : 'asserting' }
KSOfficialCase >> read: aName from: aFileName failsWith: anErrorClass [

	self load: aName.
	self should: [ self structFrom: (KSStream onFile: (KSReferences data: aFileName)) ] raise: anErrorClass
]

{ #category : 'asserting' }
KSOfficialCase >> readPart: aName from: aFileName failsWith: anErrorClass [
	"The read fails, and what was read before is looked at."

	self load: aName.
	self
		should: [ self structFrom: (KSStream onFile: (KSReferences data: aFileName)) ]
		raise: anErrorClass
		withExceptionDo: [ :error | struct := error topStruct ]
]

{ #category : 'reading' }
KSOfficialCase >> structFrom: aStream [
	"Answer the structure of my description that starts here. My subclasses do it in different ways."

	^ self subclassResponsibility
]

{ #category : 'asserting' }
KSOfficialCase >> value: aString failsWith: anErrorClass [

	self should: [ description evaluate: aString in: struct ] raise: anErrorClass
]

{ #category : 'asserting' }
KSOfficialCase >> value: aString is: anotherString [
	"Both are expressions. `null` is no expression of the language: it says that a field is not there."

	| value |
	value := self plain: (description evaluate: aString in: struct).
	anotherString = 'null' ifTrue: [ ^ self assert: value isNil ].
	value isFloat
		ifTrue: [ self assert: value closeTo: (self expected: anotherString) ]
		ifFalse: [ self assert: value equals: (self plain: (self expected: anotherString)) ]
]
