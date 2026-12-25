"
I am a mapping of a YAML text. I keep the order of the entries and the node of every key. Keys are compared as they are written.

	map := KSYamlReader read: 'id: png'.
	(map at: 'id') text                                ""'png'""
	map keysAndValuesDo: [ :key :node | ... ]          ""both are nodes""
"
Class {
	#name : 'KSYamlMap',
	#superclass : 'KSYamlNode',
	#instVars : [
		'keys',
		'values'
	],
	#category : 'Kaitai-Core-Yaml',
	#package : 'Kaitai-Core',
	#tag : 'Yaml'
}

{ #category : 'accessing' }
KSYamlMap >> at: aString [
	"Answer the node of a key, or nil."

	^ values at: aString ifAbsent: [ nil ]
]

{ #category : 'accessing' }
KSYamlMap >> at: aKeyNode put: aNode [

	keys add: aKeyNode.
	^ values at: aKeyNode text put: aNode
]

{ #category : 'testing' }
KSYamlMap >> includesKey: aString [

	^ values includesKey: aString
]

{ #category : 'initialization' }
KSYamlMap >> initialize [

	super initialize.
	keys := OrderedCollection new.
	values := OrderedDictionary new
]

{ #category : 'testing' }
KSYamlMap >> isMap [

	^ true
]

{ #category : 'accessing' }
KSYamlMap >> keys [
	"Answer the nodes of my keys."

	^ keys
]

{ #category : 'enumerating' }
KSYamlMap >> keysAndValuesDo: aBlock [
	"Evaluate aBlock with the node of every key and the node of its value."

	keys do: [ :key | aBlock value: key value: (values at: key text) ]
]

{ #category : 'accessing' }
KSYamlMap >> kind [

	^ 'a map'
]

{ #category : 'accessing' }
KSYamlMap >> value [

	| result |
	result := OrderedDictionary new.
	self keysAndValuesDo: [ :key :node | result at: key value put: node value ].
	^ result
]
