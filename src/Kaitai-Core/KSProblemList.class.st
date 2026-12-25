"
I collect the problems of all files of one load.

	problems := KSProblemList new.
	problems at: '/seq/0/size' in: 'png.ksy' do: [ KSExpressionParser parse: '1 +' ].
	problems errors size    ""1""
"
Class {
	#name : 'KSProblemList',
	#superclass : 'Object',
	#instVars : [
		'items'
	],
	#category : 'Kaitai-Core-Loading',
	#package : 'Kaitai-Core',
	#tag : 'Loading'
}

{ #category : 'adding' }
KSProblemList >> add: aProblem [
	"The same problem can be met twice, as when several cases of a `switch-on` share a size."

	items
		detect: [ :each | each path = aProblem path and: [ each text = aProblem text and: [ each fileName = aProblem fileName ] ] ]
		ifNone: [ items add: aProblem ]
]

{ #category : 'checking' }
KSProblemList >> at: aPath in: aFileName do: aBlock [
	"Answer the value of aBlock, or nil after adding the problem it finds."

	^ aBlock
		  on: KSExpressionError
		  do: [ :error |
				  self add: (KSProblem error: error problem at: aPath in: aFileName).
				  nil ]
]

{ #category : 'checking' }
KSProblemList >> during: aBlock [
	"Answer the value of aBlock, or nil when it leaves a part that cannot be understood."

	^ aBlock
		  on: KSProblemFound
		  do: [ :found |
				  self add: found problem.
				  nil ]
]

{ #category : 'accessing' }
KSProblemList >> errors [

	^ items select: [ :each | each isError ]
]

{ #category : 'testing' }
KSProblemList >> hasErrors [

	^ items anySatisfy: [ :each | each isError ]
]

{ #category : 'initialization' }
KSProblemList >> initialize [

	super initialize.
	items := OrderedCollection new
]

{ #category : 'checking' }
KSProblemList >> signalErrors [
	"Refuse the description when anything is wrong with it."

	self hasErrors ifTrue: [
			KSDescriptionError new
				problems: self errors;
				signal ]
]

{ #category : 'accessing' }
KSProblemList >> warnings [

	^ items reject: [ :each | each isError ]
]
