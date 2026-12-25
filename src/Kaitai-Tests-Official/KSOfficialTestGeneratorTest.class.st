"
I check that every official case has its test, and that nobody has changed a generated test by hand. When the official tests or their generator change, generate the tests again:

```smalltalk
KSOfficialTestGenerator new generate
```
"
Class {
	#name : 'KSOfficialTestGeneratorTest',
	#superclass : 'TestCase',
	#instVars : [
		'generator'
	],
	#category : 'Kaitai-Tests-Official',
	#package : 'Kaitai-Tests-Official'
}

{ #category : 'running' }
KSOfficialTestGeneratorTest >> assert: aClass isMadeFrom: methods [
	"Compare the code and not the text: the formatter differs between the versions of Pharo."

	self assertCollection: aClass localSelectors hasSameElements: methods keys.
	methods keysAndValuesDo: [ :selector :source | self assert: (aClass >> selector) ast equals: (OCParser parseMethod: source) ]
]

{ #category : 'running' }
KSOfficialTestGeneratorTest >> setUp [

	super setUp.
	generator := KSOfficialTestGenerator new
]

{ #category : 'tests' }
KSOfficialTestGeneratorTest >> testLeftOutCasesExist [
	"A case that is gone must not stay in the list."

	generator leftOut keysDo: [ :each | self assert: (KSReferences tests / (each , '.ksy')) exists ]
]

{ #category : 'tests' }
KSOfficialTestGeneratorTest >> testRefusalsAreUpToDate [

	self assert: KSOfficialRefusalTest isMadeFrom: generator refusalMethods
]

{ #category : 'tests' }
KSOfficialTestGeneratorTest >> testSpecificationsAreUpToDate [

	self assert: KSOfficialTest isMadeFrom: generator specificationMethods
]
