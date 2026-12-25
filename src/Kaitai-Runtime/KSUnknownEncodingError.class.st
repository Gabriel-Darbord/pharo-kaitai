"
I say that a description names an encoding this library does not know. #encodingName answers the name. I am raised when a text in that encoding is read, not when the description is loaded, which only gives a warning.
"
Class {
	#name : 'KSUnknownEncodingError',
	#superclass : 'KSReadError',
	#instVars : [
		'encodingName'
	],
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'signaling' }
KSUnknownEncodingError class >> signalFor: aString [

	^ self new
		  encodingName: aString;
		  signal
]

{ #category : 'accessing' }
KSUnknownEncodingError >> encodingName [

	^ encodingName
]

{ #category : 'accessing' }
KSUnknownEncodingError >> encodingName: aString [

	encodingName := aString
]

{ #category : 'accessing' }
KSUnknownEncodingError >> problem [

	^ 'unknown encoding ' , encodingName printString
]
