"
I find the files of the Kaitai Struct project that the checks need: its official tests, and its library of formats.

They are not part of this repository. `scripts/fetch-references.sh` gets both at a fixed commit and puts them in the folder `references` of the working directory. Another folder can be named with the environment variable `KAITAI_REFERENCES`, or with `KSReferences directory:`.

```smalltalk
KSReferences format: 'expr_0'
```
"
Class {
	#name : 'KSReferences',
	#superclass : 'Object',
	#classInstVars : [
		'directory'
	],
	#category : 'Kaitai-Conformance-Official',
	#package : 'Kaitai-Conformance',
	#tag : 'Official'
}

{ #category : 'accessing' }
KSReferences class >> data: aName [
	"Answer a binary file of the official tests."

	^ self tests / 'src' / aName
]

{ #category : 'accessing' }
KSReferences class >> directory [

	^ directory ifNil: [
			  (OSEnvironment current at: 'KAITAI_REFERENCES' ifAbsent: [ nil ])
				  ifNil: [ FileSystem workingDirectory / 'references' ]
				  ifNotNil: [ :path | path asFileReference ] ]
]

{ #category : 'accessing' }
KSReferences class >> directory: aFileReference [

	directory := aFileReference
]

{ #category : 'accessing' }
KSReferences class >> existing: aFileReference [

	aFileReference exists ifFalse: [
			self error: (String streamContents: [ :stream |
					 stream << 'There is no ' << aFileReference pathString << '. Run scripts/fetch-references.sh first.' ]) ].
	^ aFileReference
]

{ #category : 'accessing' }
KSReferences class >> format: aName [
	"Answer the description of an official test."

	^ self formats / (aName , '.ksy')
]

{ #category : 'accessing' }
KSReferences class >> formats [
	"Answer the folder of the descriptions of the official tests."

	^ self tests / 'formats'
]

{ #category : 'accessing' }
KSReferences class >> importPaths [

	^ {
		  self formats.
		  self library.
		  (self formats / 'ks_path') }
]

{ #category : 'accessing' }
KSReferences class >> library [
	"Answer the folder of kaitai_struct_formats."

	^ self existing: self directory / 'formats'
]

{ #category : 'accessing' }
KSReferences class >> realFiles [
	"Answer the folder that `scripts/fetch-real-files.sh` makes: real files, their table, and what the official Python runtime reads from them."

	| folder |
	folder := self directory / 'real'.
	folder exists ifFalse: [
			self error:
				(String streamContents: [ :stream |
					 stream << 'There is no ' << folder pathString << '. Run scripts/fetch-real-files.sh first.' ]) ].
	^ folder
]

{ #category : 'accessing' }
KSReferences class >> refusedFormat: aName [
	"Answer a description of the official tests that must be refused."

	^ self tests / 'formats_err' / (aName , '.ksy')
]

{ #category : 'accessing' }
KSReferences class >> specifications [

	^ self tests / 'spec' / 'ks'
]

{ #category : 'accessing' }
KSReferences class >> tests [
	"Answer the folder of kaitai_struct_tests."

	^ self existing: self directory / 'tests'
]
