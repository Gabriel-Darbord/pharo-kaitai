"
I say where a text is not the YAML that descriptions use, and what was expected there. Lines and columns count from 1.

	[ KSYamlReader read: 'a: b: c' ]
		on: KSYamlError
		do: [ :error | error messageText ]    ""'1:5: mapping values are not allowed here'""
"
Class {
	#name : 'KSYamlError',
	#superclass : 'KSError',
	#instVars : [
		'line',
		'column',
		'problem'
	],
	#category : 'Kaitai-Core-Yaml',
	#package : 'Kaitai-Core',
	#tag : 'Yaml'
}

{ #category : 'accessing' }
KSYamlError >> column [

	^ column
]

{ #category : 'accessing' }
KSYamlError >> line [

	^ line
]

{ #category : 'initialization' }
KSYamlError >> line: anInteger column: anotherInteger problem: aString [

	line := anInteger.
	column := anotherInteger.
	problem := aString
]

{ #category : 'accessing' }
KSYamlError >> messageText [

	^ String streamContents: [ :out |
			  out print: line.
			  out << $:.
			  out print: column.
			  out << ': ' << problem ]
]

{ #category : 'accessing' }
KSYamlError >> problem [

	^ problem
]
