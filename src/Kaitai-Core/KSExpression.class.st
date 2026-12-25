"
I am a node of the syntax tree of an expression, as KSExpressionParser makes it. Every form of the language has a subclass of mine.

	expression := KSExpressionParser parse: 'len * 2 + 1'.
	expression resolveIn: aScope.         ""computes the types and finds the fields; signals a KSExpressionError for a mistake""
	expression evaluateIn: aStruct        ""answers the value for one structure""

#resolveIn: must come first: it stores my type, and in names the field or operation they stand for. After it I do not change, so one expression serves all the structures of its type.

The generator of classes visits me with #acceptGenerator:.
"
Class {
	#name : 'KSExpression',
	#superclass : 'Object',
	#instVars : [
		'type',
		'path',
		'source'
	],
	#category : 'Kaitai-Core-Expressions',
	#package : 'Kaitai-Core',
	#tag : 'Expressions'
}

{ #category : 'visiting' }
KSExpression >> acceptGenerator: aGenerator [
	"Answer my source, which aGenerator writes."

	^ self subclassResponsibility
]

{ #category : 'resolving' }
KSExpression >> computeTypeIn: aScope [

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
KSExpression >> constantValue [
	"Answer the value I have in every structure, or nil when the data decides it."

	self isConstant ifFalse: [ ^ nil ].
	^ [ self evaluateIn: nil ]
		  on: ZeroDivide
		  do: [ :error | error return: nil ]
]

{ #category : 'evaluating' }
KSExpression >> evaluateIn: aStruct [
	"Answer my value for a KSInterpretedStruct."

	^ self subclassResponsibility
]

{ #category : 'testing' }
KSExpression >> isConstant [
	"Answer whether I have the same value in every structure."

	^ self isLiteral
]

{ #category : 'testing' }
KSExpression >> isLiteral [

	^ false
]

{ #category : 'testing' }
KSExpression >> isName [
	"Answer whether I am nothing but the name of a field."

	^ false
]

{ #category : 'accessing' }
KSExpression >> path [
	"Answer the place in the file where I am written, or nil when I am a part of another expression."

	^ path
]

{ #category : 'accessing' }
KSExpression >> path: aString [

	path := aString
]

{ #category : 'resolving' }
KSExpression >> resolve: anExpression in: aScope expecting: aBlock named: aString [
	"Resolve a part of me, and refuse it when aBlock answers false for its type."

	| found |
	found := anExpression resolveIn: aScope.
	(aBlock value: found) ifFalse: [
		^ KSExpressionError signal: (String streamContents: [ :stream | stream << 'expected ' << aString << ', found ' << found label ]) ].
	^ found
]

{ #category : 'resolving' }
KSExpression >> resolveIn: aScope [
	"Find what my names stand for and compute my type. Answer the type."

	type := self computeTypeIn: aScope.
	^ type
]

{ #category : 'resolving' }
KSExpression >> resolveIn: aScope castTo: aType [
	"Resolve me below a cast. Only a list between brackets gets another value from it."

	^ self resolveIn: aScope
]

{ #category : 'accessing' }
KSExpression >> sizeInBits [
	"Answer the size my value has in the data, or nil when it depends on the data."

	^ nil
]

{ #category : 'accessing' }
KSExpression >> source [
	"Answer the text I was made from, or nil when I am a part of another expression."

	^ source
]

{ #category : 'accessing' }
KSExpression >> source: aString [

	source := aString
]

{ #category : 'accessing' }
KSExpression >> type [
	"Answer the KSType of my values. It is known after #resolveIn:."

	^ type
]
