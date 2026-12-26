"
I am one rule of `valid`, or the value that `contents` wants. selector is the operation of KSOperators that checks me and signals a KSValidationError.
"
Class {
	#name : 'KSRule',
	#superclass : 'Object',
	#instVars : [
		'selector',
		'expressions',
		'path'
	],
	#category : 'Kaitai-Core-Model',
	#package : 'Kaitai-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
KSRule class >> selector: aSymbol expressions: aCollection path: aPath [

	^ self new setSelector: aSymbol expressions: aCollection path: aPath
]

{ #category : 'reading' }
KSRule >> check: aValue in: aStruct [

	| values |
	selector == #validateInEnum: ifTrue: [ ^ KSOperators validateInEnum: aValue ].
	values := expressions collect: [ :each | each evaluateIn: aStruct ].
	selector == #validate:anyOf: ifTrue: [ ^ KSOperators validate: aValue anyOf: values ].
	selector == #validate:when:expression: ifTrue: [
		^ KSOperators validate: aValue when: values first expression: expressions first source ].
	^ KSOperators perform: selector with: aValue with: values first
]

{ #category : 'checking' }
KSRule >> checkIn: aScope [

	| operator |
	selector == #validateInEnum: ifTrue: [
			aScope itemType isEnumType ifFalse: [
				aScope
					report: path
					during: [ KSExpressionError signal: 'expected a field that has an `enum`, found ' , aScope itemType label ] ].
			^ self ].
	selector == #validate:when:expression: ifTrue: [ ^ aScope checkBoolean: expressions first ].
	operator := (#( #validate:equals: #validate:anyOf: ) includes: selector)
		            ifTrue: [ '==' ]
		            ifFalse: [ '<' ].
	expressions do: [ :each |
			aScope
				check: each
				expecting: [ :type | aScope itemType canCompare: type with: operator ]
				named: 'something to compare with ' , aScope itemType label ]
]

{ #category : 'accessing' }
KSRule >> expressions [

	^ expressions
]

{ #category : 'accessing' }
KSRule >> path [

	^ path
]

{ #category : 'accessing' }
KSRule >> selector [

	^ selector
]

{ #category : 'initialization' }
KSRule >> setSelector: aSymbol expressions: aCollection path: aPath [

	selector := aSymbol.
	expressions := aCollection.
	path := aPath
]
