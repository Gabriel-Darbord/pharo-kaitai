"
I read the files of `scripts/real-files.tsv` and compare every value with what the official Python runtime has read. I have one test for each folder of the library of formats. My subclasses say in which of the two ways the files are read.

I need the files that `scripts/fetch-real-files.sh` gets.
"
Class {
	#name : 'KSRealFileTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests-Files',
	#package : 'Kaitai-Tests-Files'
}

{ #category : 'testing' }
KSRealFileTest class >> isAbstract [

	^ self == KSRealFileTest
]

{ #category : 'running' }
KSRealFileTest >> assertFolder: aName [

	| files |
	files := KSRealFile inFolder: aName.
	self denyEmpty: files.
	files do: [ :each | self assertEmpty: (self differencesOf: each) ]
]

{ #category : 'accessing' }
KSRealFileTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'running' }
KSRealFileTest >> differencesOf: aRealFile [

	^ self subclassResponsibility
]

{ #category : 'tests' }
KSRealFileTest >> testArchive [

	self assertFolder: 'archive'
]

{ #category : 'tests' }
KSRealFileTest >> testDatabase [

	self assertFolder: 'database'
]

{ #category : 'tests' }
KSRealFileTest >> testEveryFolderHasATest [
	"A new file in the table must not be forgotten."

	| tests |
	tests := (self class allTestSelectors flatCollect: [ :each |
		          (self class lookupSelector: each) literals select: [ :literal | literal isString and: [ literal isSymbol not ] ] ]) asSet.
	KSRealFile all do: [ :each | self assertCollection: tests includesAll: { each folder } ]
]

{ #category : 'tests' }
KSRealFileTest >> testExecutable [

	self assertFolder: 'executable'
]

{ #category : 'tests' }
KSRealFileTest >> testFilesystem [

	self assertFolder: 'filesystem'
]

{ #category : 'tests' }
KSRealFileTest >> testFirmware [

	self assertFolder: 'firmware'
]

{ #category : 'tests' }
KSRealFileTest >> testFont [

	self assertFolder: 'font'
]

{ #category : 'tests' }
KSRealFileTest >> testGeospatial [

	self assertFolder: 'geospatial'
]

{ #category : 'tests' }
KSRealFileTest >> testImage [

	self assertFolder: 'image'
]

{ #category : 'tests' }
KSRealFileTest >> testLog [

	self assertFolder: 'log'
]

{ #category : 'tests' }
KSRealFileTest >> testMedia [

	self assertFolder: 'media'
]

{ #category : 'tests' }
KSRealFileTest >> testNetwork [

	self assertFolder: 'network'
]

{ #category : 'tests' }
KSRealFileTest >> testNumberOfFormats [

	self assert: (KSRealFile all collect: [ :each | each format ] as: Set) size >= 25
]

{ #category : 'tests' }
KSRealFileTest >> testSerialization [

	self assertFolder: 'serialization'
]

{ #category : 'tests' }
KSRealFileTest >> testThreeDimensions [

	self assertFolder: '3d'
]

{ #category : 'tests' }
KSRealFileTest >> testWindows [

	self assertFolder: 'windows'
]
