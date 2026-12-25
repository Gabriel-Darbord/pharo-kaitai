"
I leave the part of a description that cannot be understood. KSProblemList catches me, keeps my problem, and goes on with the next part, so that one load tells all the problems.
"
Class {
	#name : 'KSProblemFound',
	#superclass : 'KSError',
	#instVars : [
		'problem'
	],
	#category : 'Kaitai-Core-Loading',
	#package : 'Kaitai-Core',
	#tag : 'Loading'
}

{ #category : 'accessing' }
KSProblemFound >> messageText [

	^ problem printString
]

{ #category : 'accessing' }
KSProblemFound >> problem [

	^ problem
]

{ #category : 'accessing' }
KSProblemFound >> problem: aProblem [

	problem := aProblem
]
