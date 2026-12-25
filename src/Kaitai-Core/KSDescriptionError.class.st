"
I say that a description was refused, with all the problems found.

	[ KSDescription fromFile: 'png.ksy' ]
		on: KSDescriptionError
		do: [ :error | error problems first path ]    ""'/seq/0/size'""
"
Class {
	#name : 'KSDescriptionError',
	#superclass : 'KSError',
	#instVars : [
		'problems'
	],
	#category : 'Kaitai-Core-Loading',
	#package : 'Kaitai-Core',
	#tag : 'Loading'
}

{ #category : 'accessing' }
KSDescriptionError >> messageText [

	^ Character cr asString join: (problems collect: [ :each | each printString ])
]

{ #category : 'accessing' }
KSDescriptionError >> problems [
	"Answer the KSProblems, which are all errors."

	^ problems
]

{ #category : 'accessing' }
KSDescriptionError >> problems: aCollection [

	problems := aCollection
]
