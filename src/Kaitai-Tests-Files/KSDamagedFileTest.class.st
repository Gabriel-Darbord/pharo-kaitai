"
I read 2,000 damaged files in both ways. Each gives a result or an error of the library, in a bounded time and with a bounded memory. See KSDamagedFile for the damage.
"
Class {
	#name : 'KSDamagedFileTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests-Files',
	#package : 'Kaitai-Tests-Files'
}

{ #category : 'running' }
KSDamagedFileTest >> assertNoProblemWithReaders: aDictionary [
	"The dictionary has for each format a block that reads bytes."

	| sources problems |
	sources := KSDamagedFile sources.
	problems := (1 to: self numberOfFiles)
		            collect: [ :number |
				            | damaged |
				            damaged := KSDamagedFile number: number from: sources.
				            damaged problemWhenReadBy: (aDictionary at: damaged file format) ]
		            thenReject: [ :each | each isNil ].
	self assertEmpty: problems
]

{ #category : 'accessing' }
KSDamagedFileTest >> defaultTimeLimit [

	^ 10 minutes
]

{ #category : 'running' }
KSDamagedFileTest >> generatedReaders [

	| number |
	number := 0.
	^ self readersFrom: [ :file |
			  | class |
			  number := number + 1.
			  class := KSClassGenerator new
				           packageName: self packageName;
				           prefix: 'KSDamaged' , number asString;
				           generate: file description.
			  [ :bytes | class fromBytes: bytes ] ]
]

{ #category : 'running' }
KSDamagedFileTest >> interpreters [

	^ self readersFrom: [ :file |
			  | description |
			  description := file description.
			  [ :bytes | description readBytes: bytes ] ]
]

{ #category : 'running' }
KSDamagedFileTest >> linesOf: aDamagedFile readBy: aBlock [

	^ (KSValueDump ofRead: [ aBlock value: aDamagedFile bytes ]) lines
]

{ #category : 'accessing' }
KSDamagedFileTest >> numberOfFiles [

	^ 2000
]

{ #category : 'accessing' }
KSDamagedFileTest >> packageName [

	^ 'Kaitai-Scratch-Damaged'
]

{ #category : 'running' }
KSDamagedFileTest >> readersFrom: aBlock [
	"aBlock gets a real file and answers what reads its format."

	| readers |
	readers := Dictionary new.
	KSDamagedFile sources do: [ :each | readers at: each format ifAbsentPut: [ aBlock value: each ] ].
	^ readers
]

{ #category : 'running' }
KSDamagedFileTest >> tearDown [

	self packageOrganizer packageNamed: self packageName ifPresent: [ :package | package removeFromSystem ].
	super tearDown
]

{ #category : 'tests' }
KSDamagedFileTest >> testBothWaysReadTheSame [
	"The values, and the errors with their paths and offsets, are equal. Only the interpreter knows the places of the fields."

	| sources interpreters classes |
	sources := KSDamagedFile sources.
	interpreters := self interpreters.
	classes := self generatedReaders.
	1 to: self numberOfFiles do: [ :number |
			| damaged file |
			damaged := KSDamagedFile number: number from: sources.
			file := damaged file.
			self assertEmpty: (file
					 differencesOf: (self linesOf: damaged readBy: (classes at: file format))
					 from: ((self linesOf: damaged readBy: (interpreters at: file format)) reject: [ :each | file isPlace: each ])) ]
]

{ #category : 'tests' }
KSDamagedFileTest >> testGenerated [

	self assertNoProblemWithReaders: self generatedReaders
]

{ #category : 'tests' }
KSDamagedFileTest >> testInterpreted [

	self assertNoProblemWithReaders: self interpreters
]

{ #category : 'tests' }
KSDamagedFileTest >> testSameNumberGivesSameDamage [

	| sources |
	sources := KSDamagedFile sources.
	1 to: 20 do: [ :number |
		self assert: (KSDamagedFile number: number from: sources) bytes equals: (KSDamagedFile number: number from: sources) bytes ]
]
