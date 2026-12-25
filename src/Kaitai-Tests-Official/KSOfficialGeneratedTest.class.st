"
I run the official tests with classes made from the descriptions. Each test makes the classes it needs and removes them.
"
Class {
	#name : 'KSOfficialGeneratedTest',
	#superclass : 'KSOfficialTest',
	#category : 'Kaitai-Tests-Official',
	#package : 'Kaitai-Tests-Official'
}

{ #category : 'testing' }
KSOfficialGeneratedTest class >> shouldInheritSelectors [

	^ true
]

{ #category : 'accessing' }
KSOfficialGeneratedTest >> packageName [

	^ 'Kaitai-Scratch-Official'
]

{ #category : 'running' }
KSOfficialGeneratedTest >> structFrom: aStream [

	| class |
	class := KSClassGenerator new
		         packageName: self packageName;
		         prefix: 'KSScratch';
		         generate: description.
	^ class fromStream: aStream
]

{ #category : 'running' }
KSOfficialGeneratedTest >> tearDown [

	self packageOrganizer packageNamed: self packageName ifPresent: [ :package | package removeFromSystem ].
	super tearDown
]
