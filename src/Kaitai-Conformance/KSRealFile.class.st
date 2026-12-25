"
I am a file made by another program, and the description of the library that reads it. `scripts/real-files.tsv` lists us with our address and checksum, and `scripts/fetch-real-files.sh` gets us.

The official compiler and its Python runtime have read the same file and written each value as text, see KSValueDump. My differences are the lines where Pharo reads something else.

```smalltalk
| file |
file := KSRealFile all first.
file differencesWhenInterpreted.
file differencesWhenGenerated
```
"
Class {
	#name : 'KSRealFile',
	#superclass : 'Object',
	#instVars : [
		'format',
		'checksum',
		'source'
	],
	#category : 'Kaitai-Conformance-Files',
	#package : 'Kaitai-Conformance',
	#tag : 'Files'
}

{ #category : 'instance creation' }
KSRealFile class >> all [
	"Answer every file of the table."

	^ (KSReferences realFiles / 'real-files.tsv') contents lines
		  reject: [ :each | each isEmpty or: [ each beginsWith: '#' ] ]
		  thenCollect: [ :each | self fromRow: each ]
]

{ #category : 'instance creation' }
KSRealFile class >> fromRow: aString [
	"A row has the description, the checksum, the size and the address, with a tab between them."

	| cells |
	cells := Character tab split: aString.
	^ self new setFormat: cells first checksum: cells second source: cells last
]

{ #category : 'instance creation' }
KSRealFile class >> inFolder: aName [
	"Answer the files whose description is in a folder of the library, such as 'image'."

	^ self all select: [ :each | each folder = aName ]
]

{ #category : 'comparing' }
KSRealFile >> description [

	^ KSDescription fromFile: KSReferences library / (format , '.ksy') importPaths: KSReferences importPaths
]

{ #category : 'comparing' }
KSRealFile >> differencesOf: lines from: expectedLines [
	"Answer a text for each of the first lines that differ."

	| differences |
	differences := OrderedCollection new.
	1 to: (lines size max: expectedLines size) do: [ :index |
			| line expectedLine |
			line := lines at: index ifAbsent: [ 'nothing' ].
			expectedLine := expectedLines at: index ifAbsent: [ 'nothing' ].
			line = expectedLine ifFalse: [
					differences add: (String streamContents: [ :out | out << self name << ': ' << line << ', but Python has ' << expectedLine ]).
					differences size = 5 ifTrue: [ ^ differences ] ] ].
	^ differences
]

{ #category : 'comparing' }
KSRealFile >> differencesWhenGenerated [
	"Generated classes do not know the places of their fields."

	^ self withGeneratedClassDo: [ :class |
			  self
				  differencesOf: (KSValueDump ofRead: [ class fromFile: self file ]) lines
				  from: (self expected reject: [ :each | self isPlace: each ]) ]
]

{ #category : 'comparing' }
KSRealFile >> differencesWhenInterpreted [

	^ self differencesOf: (KSValueDump ofRead: [ self description readFile: self file ]) lines from: self expected
]

{ #category : 'comparing' }
KSRealFile >> expected [
	"Answer the lines that Python has written."

	^ (KSReferences realFiles / 'expected' / (self name , '.txt')) contents lines
]

{ #category : 'comparing' }
KSRealFile >> file [

	^ KSReferences realFiles / 'files' / checksum
]

{ #category : 'comparing' }
KSRealFile >> folder [

	^ ($/ split: format) first
]

{ #category : 'comparing' }
KSRealFile >> format [
	"Answer the path of the description in the library, without its extension."

	^ format
]

{ #category : 'comparing' }
KSRealFile >> isPlace: aLine [
	"Answer whether a line tells where a field lies: its second word is `@`. A path has no space."

	| index |
	index := aLine indexOf: Character space.
	^ index > 0 and: [ (aLine at: index + 1) = $@ ]
]

{ #category : 'comparing' }
KSRealFile >> name [

	^ ($/ split: format) last , '-' , (checksum first: 12)
]

{ #category : 'comparing' }
KSRealFile >> packageName [
	"Answer the package for the classes that only live while I am compared."

	^ 'Kaitai-Scratch-Files'
]

{ #category : 'printing' }
KSRealFile >> printOn: aStream [

	aStream << self name
]

{ #category : 'comparing' }
KSRealFile >> setFormat: aString checksum: anotherString source: anAddress [

	format := aString.
	checksum := anotherString.
	source := anAddress
]

{ #category : 'comparing' }
KSRealFile >> source [
	"Answer the address the file comes from."

	^ source
]

{ #category : 'comparing' }
KSRealFile >> withGeneratedClassDo: aBlock [
	"Give aBlock a class made from my description. The classes are removed afterwards."

	^ [
		  aBlock value: (KSClassGenerator new
				   packageName: self packageName;
				   prefix: 'KSScratch';
				   generate: self description) ] ensure: [
		  self packageOrganizer packageNamed: self packageName ifPresent: [ :package | package removeFromSystem ] ]
]
