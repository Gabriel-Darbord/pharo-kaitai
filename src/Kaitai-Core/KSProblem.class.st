"
I am one thing the loader found in a description: an error, or a warning. I say in which file, at which path in it, and what was expected.

	problem := KSProblem error: 'expected an integer' at: '/seq/0/size' in: 'png.ksy'.
	problem printString    ""'png.ksy: /seq/0/size: error: expected an integer'""

A file that is no YAML has no paths: I then know a line and a column.
"
Class {
	#name : 'KSProblem',
	#superclass : 'Object',
	#instVars : [
		'isError',
		'path',
		'text',
		'fileName',
		'line',
		'column'
	],
	#category : 'Kaitai-Core-Loading',
	#package : 'Kaitai-Core',
	#tag : 'Loading'
}

{ #category : 'instance creation' }
KSProblem class >> error: aString at: aPath in: aFileName [

	^ self new
		  setText: aString
		  path: aPath
		  fileName: aFileName
		  isError: true
]

{ #category : 'instance creation' }
KSProblem class >> warning: aString at: aPath in: aFileName [

	^ self new
		  setText: aString
		  path: aPath
		  fileName: aFileName
		  isError: false
]

{ #category : 'accessing' }
KSProblem >> column [

	^ column
]

{ #category : 'accessing' }
KSProblem >> fileName [

	^ fileName
]

{ #category : 'testing' }
KSProblem >> isError [

	^ isError
]

{ #category : 'accessing' }
KSProblem >> line [
	"Answer the line where the YAML breaks off, or nil when I have a path."

	^ line
]

{ #category : 'initialization' }
KSProblem >> line: anInteger column: anotherInteger [

	line := anInteger.
	column := anotherInteger
]

{ #category : 'accessing' }
KSProblem >> path [
	"Answer the path in the file, such as '/seq/0/size', or nil when the file is no YAML."

	^ path
]

{ #category : 'accessing' }
KSProblem >> place [
	"Answer the path, or the line and the column."

	line ifNil: [ ^ path ].
	^ String streamContents: [ :stream | stream << line printString << ':' << column printString ]
]

{ #category : 'printing' }
KSProblem >> printOn: aStream [

	aStream << (fileName ifNil: [ 'description' ]) << ': ' << self place << ': ' << (isError
		 ifTrue: [ 'error' ]
		 ifFalse: [ 'warning' ]) << ': ' << text
]

{ #category : 'initialization' }
KSProblem >> setText: aString path: aPath fileName: aFileName isError: aBoolean [

	text := aString.
	path := aPath.
	fileName := aFileName.
	isError := aBoolean
]

{ #category : 'accessing' }
KSProblem >> text [
	"Answer what is wrong, without the place."

	^ text
]
