"
I am a list of a YAML text, written with dashes or between brackets.

	(KSYamlReader read: '[1, two]') value    ""#(1 'two')""
"
Class {
	#name : 'KSYamlSequence',
	#superclass : 'KSYamlNode',
	#instVars : [
		'items'
	],
	#category : 'Kaitai-Core-Yaml',
	#package : 'Kaitai-Core',
	#tag : 'Yaml'
}

{ #category : 'accessing' }
KSYamlSequence >> add: aNode [

	^ items add: aNode
]

{ #category : 'initialization' }
KSYamlSequence >> initialize [

	super initialize.
	items := OrderedCollection new
]

{ #category : 'testing' }
KSYamlSequence >> isSequence [

	^ true
]

{ #category : 'accessing' }
KSYamlSequence >> items [

	^ items
]

{ #category : 'accessing' }
KSYamlSequence >> kind [

	^ 'a list'
]

{ #category : 'accessing' }
KSYamlSequence >> value [

	^ items collect: [ :each | each value ] as: Array
]
