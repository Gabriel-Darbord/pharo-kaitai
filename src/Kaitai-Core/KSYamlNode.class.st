"
I am one node of a YAML text, and I know where it starts. My subclasses are KSYamlScalar, KSYamlSequence and KSYamlMap.

	(KSYamlReader read: 'seq: [1, two]') at: 'seq'    ""a KSYamlSequence with two scalars""
"
Class {
	#name : 'KSYamlNode',
	#superclass : 'Object',
	#instVars : [
		'line',
		'column'
	],
	#category : 'Kaitai-Core-Yaml',
	#package : 'Kaitai-Core',
	#tag : 'Yaml'
}

{ #category : 'accessing' }
KSYamlNode >> column [

	^ column
]

{ #category : 'testing' }
KSYamlNode >> isMap [

	^ false
]

{ #category : 'testing' }
KSYamlNode >> isNull [

	^ false
]

{ #category : 'testing' }
KSYamlNode >> isScalar [

	^ false
]

{ #category : 'testing' }
KSYamlNode >> isSequence [

	^ false
]

{ #category : 'testing' }
KSYamlNode >> isText [
	"Answer whether I am a scalar that stands for a text, and not for a number, a boolean or nothing."

	^ false
]

{ #category : 'accessing' }
KSYamlNode >> kind [
	"Answer the words that name me in an error."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
KSYamlNode >> line [

	^ line
]

{ #category : 'initialization' }
KSYamlNode >> line: anInteger column: anotherInteger [

	line := anInteger.
	column := anotherInteger
]

{ #category : 'printing' }
KSYamlNode >> printOn: aStream [

	super printOn: aStream.
	aStream << '('.
	aStream print: self value.
	aStream << ')'
]

{ #category : 'accessing' }
KSYamlNode >> text [
	"Answer what a map finds me by when I am a key. A list or a map as key is allowed in YAML, but is never found by a text."

	^ self
]

{ #category : 'accessing' }
KSYamlNode >> value [
	"Answer what I stand for: a text, a number, a boolean, nil, an array or a dictionary."

	^ self subclassResponsibility
]
