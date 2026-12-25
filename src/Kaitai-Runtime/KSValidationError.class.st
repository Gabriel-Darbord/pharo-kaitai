"
I say that a value was read, and that it breaks the `valid` or `contents` of its field. My subclasses say which rule was broken.

	[ png readBytes: 'not a png' asByteArray ]
		on: KSValidationError
		do: [ :error | error value -> error expected ]
"
Class {
	#name : 'KSValidationError',
	#superclass : 'KSReadError',
	#instVars : [
		'value',
		'expected'
	],
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'signaling' }
KSValidationError class >> signalValue: anObject expected: anotherObject [

	^ self new
		  value: anObject expected: anotherObject;
		  signal
]

{ #category : 'accessing' }
KSValidationError >> expected [
	"Answer what the rule compares the value with."

	^ expected
]

{ #category : 'private' }
KSValidationError >> print: anObject on: aStream [
	"Print a bounded part: the value may be a megabyte of bytes."

	aStream << (anObject printString truncateWithElipsisTo: 80)
]

{ #category : 'accessing' }
KSValidationError >> problem [

	^ String streamContents: [ :out |
			  out << self rule << ' '.
			  self print: expected on: out.
			  out << ', but found '.
			  self print: value on: out ]
]

{ #category : 'accessing' }
KSValidationError >> rule [
	"Answer the words that come before the expected value."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
KSValidationError >> value [
	"Answer the value found in the data."

	^ value
]

{ #category : 'initialization' }
KSValidationError >> value: anObject expected: anotherObject [

	value := anObject.
	expected := anotherObject
]
