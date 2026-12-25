"
I check the checks: the official tests and the comparison with real files must find a fault that KSPlantedFault puts into the reader.
"
Class {
	#name : 'KSPlantedFaultTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests-Files',
	#package : 'Kaitai-Tests-Files'
}

{ #category : 'running' }
KSPlantedFaultTest >> assert: aFault isFoundBy: aSelector [
	"The official test must fail, and so must a real file, in both ways of reading."

	{
		KSOfficialInterpreterTest.
		KSOfficialGeneratedTest } do: [ :each |
			self assert: (each run: aSelector) hasPassed.
			self deny: (aFault during: [ (each run: aSelector) hasPassed ]) ].
	self assert: (aFault during: [ KSRealFile all anySatisfy: [ :each | each differencesWhenInterpreted isNotEmpty ] ]).
	self assert: (aFault during: [ KSRealFile all anySatisfy: [ :each | each differencesWhenGenerated isNotEmpty ] ])
]

{ #category : 'tests' }
KSPlantedFaultTest >> testMethodIsPutBack [

	| method |
	method := KSStream >> #readBitsBe:.
	self assert: (KSPlantedFault wrongBitOrder during: [ (KSStream on: #[ 1 ]) readBitsBe: 1 ]) equals: 1.
	self assert: ((KSStream on: #[ 1 ]) readBitsBe: 1) equals: 0.
	self assert: KSStream >> #readBitsBe: identicalTo: method
]

{ #category : 'tests' }
KSPlantedFaultTest >> testTerminatorThatStays [

	self assert: KSPlantedFault terminatorThatStays isFoundBy: #testTermStrz
]

{ #category : 'tests' }
KSPlantedFaultTest >> testWrongBitOrder [

	self assert: KSPlantedFault wrongBitOrder isFoundBy: #testBitsSimple
]

{ #category : 'tests' }
KSPlantedFaultTest >> testWrongParent [

	self assert: KSPlantedFault wrongParent isFoundBy: #testNavParent2
]
