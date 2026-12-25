"
I load every description of the library of formats of Kaitai Struct, and make classes from it. None is left out.

I need the files that `scripts/fetch-references.sh` gets.
"
Class {
	#name : 'KSLibraryTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests-Official',
	#package : 'Kaitai-Tests-Official'
}

{ #category : 'accessing' }
KSLibraryTest >> defaultTimeLimit [

	^ 10 minutes
]

{ #category : 'running' }
KSLibraryTest >> descriptions [
	"Answer every description. One that is not right signals an error with its path."

	^ (KSReferences library allChildrenMatching: '*.ksy') collect: [ :each |
		  KSDescription fromFile: each importPaths: KSReferences importPaths ]
]

{ #category : 'accessing' }
KSLibraryTest >> packageName [

	^ 'Kaitai-Scratch-Library'
]

{ #category : 'running' }
KSLibraryTest >> tearDown [

	self packageOrganizer packageNamed: self packageName ifPresent: [ :package | package removeFromSystem ].
	super tearDown
]

{ #category : 'tests' }
KSLibraryTest >> testEveryDescriptionGivesClasses [

	self descriptions withIndexDo: [ :each :index |
			self
				assert: (KSClassGenerator new
						 packageName: self packageName;
						 prefix: 'KSLibrary' , index printString;
						 generate: each) superclass
				equals: KSGeneratedStruct ]
]

{ #category : 'tests' }
KSLibraryTest >> testEveryDescriptionLoads [

	self assert: self descriptions size equals: 195
]
