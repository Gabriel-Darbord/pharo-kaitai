"
I am the superclass of the classes that KSClassGenerator makes from a description. Each of my subclasses reads one type. It has an accessor for every field.

```smalltalk
| image |
image := Png fromFile: 'logo.png'.
image ihdr width
```

My subclasses need only the package Kaitai-Runtime. They do not keep the place of each field in the file, as the interpreter does.
"
Class {
	#name : 'KSGeneratedStruct',
	#superclass : 'KSStruct',
	#category : 'Kaitai-Runtime-Structures',
	#package : 'Kaitai-Runtime',
	#tag : 'Structures'
}

{ #category : 'description' }
KSGeneratedStruct class >> isOpaqueType [
	"A description that has a type of mine reads it itself."

	^ false
]

{ #category : 'writing' }
KSGeneratedStruct class >> ksWriteContract [
	"Describe reachable generated types without loading the compiler."

	| contract |
	contract := KSWriteContract new.
	contract addType: self seen: IdentitySet new.
	^ contract
]

{ #category : 'reading' }
KSGeneratedStruct >> ksElement: anInteger on: aStream do: aBlock [

	| start value |
	ksIndex := anInteger.
	start := aStream bitOffset.
	value := aBlock value.
	aStream bitOffset = start ifTrue: [ aStream session countEmptyElement ].
	^ value
]

{ #category : 'reading' }
KSGeneratedStruct >> ksFrom: aStream read: aStruct [
	"Read a structure whose type is the top-level type of another description, or is written in Pharo. It has no parent and is its own root."

	^ self
		  ksFrom: aStream
		  parent: nil
		  root: aStruct
		  read: aStruct
]

{ #category : 'testing' }
KSGeneratedStruct >> ksHasRead: aName [

	^ (self instVarNamed: (self class ksSelectors at: aName)) isNotNil
]

{ #category : 'reading' }
KSGeneratedStruct >> ksRepeat: anInteger on: aStream do: aBlock [
	"Evaluate aBlock, which reads an element, as often as anInteger says."

	0 to: (KSOperators present: anInteger) - 1 do: [ :index | self ksElement: index on: aStream do: aBlock ].
	ksIndex := nil
]

{ #category : 'reading' }
KSGeneratedStruct >> ksRepeatOn: aStream do: aBlock [
	"Evaluate aBlock, which reads an element, up to the end of the stream."

	| index |
	index := 0.
	[ aStream atEnd ] whileFalse: [
			self ksElement: index on: aStream do: aBlock.
			index := index + 1 ].
	ksIndex := nil
]

{ #category : 'reading' }
KSGeneratedStruct >> ksRepeatOn: aStream until: aBlock [
	"Evaluate aBlock, which reads an element, until it answers true."

	| index |
	index := 0.
	[ self ksElement: index on: aStream do: aBlock ] whileFalse: [ index := index + 1 ].
	ksIndex := nil
]
