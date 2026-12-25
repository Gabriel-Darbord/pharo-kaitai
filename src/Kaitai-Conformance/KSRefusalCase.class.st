"
I am the superclass of the tests that KSOfficialTestGenerator makes from the descriptions the official tests want to be refused, or to be loaded with a warning. The place of every problem must be the expected one. The words may differ.

```smalltalk
self refuse: 'attr_bad_size' at: #( '/seq/0/size' )
```
"
Class {
	#name : 'KSRefusalCase',
	#superclass : 'TestCase',
	#category : 'Kaitai-Conformance-Official',
	#package : 'Kaitai-Conformance',
	#tag : 'Official'
}

{ #category : 'asserting' }
KSRefusalCase >> assert: problems areAt: places [

	self assertCollection: (problems collect: [ :each | each place ] as: Set) hasSameElements: places asSet
]

{ #category : 'asserting' }
KSRefusalCase >> load: aName [

	^ KSDescription fromFile: (KSReferences refusedFormat: aName) importPaths: KSReferences importPaths
]

{ #category : 'asserting' }
KSRefusalCase >> refuse: aName at: places [

	self
		should: [ self load: aName ]
		raise: KSDescriptionError
		withExceptionDo: [ :error | self assert: error problems areAt: places ]
]

{ #category : 'asserting' }
KSRefusalCase >> warn: aName at: places [

	self assert: (self load: aName) warnings areAt: places
]
