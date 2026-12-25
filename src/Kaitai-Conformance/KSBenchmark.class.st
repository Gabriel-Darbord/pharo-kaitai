"
I measure how long a large real file takes in each way of reading it. I need the files that `scripts/fetch-real-files.sh` gets.

```smalltalk
KSBenchmark new report
```

By default I read the largest map of the table: the borders of all countries, with one structure for each point.
"
Class {
	#name : 'KSBenchmark',
	#superclass : 'Object',
	#instVars : [
		'file',
		'bytes'
	],
	#category : 'Kaitai-Conformance-Files',
	#package : 'Kaitai-Conformance',
	#tag : 'Files'
}

{ #category : 'accessing' }
KSBenchmark >> file [

	^ file
]

{ #category : 'accessing' }
KSBenchmark >> file: aRealFile [

	file := aRealFile.
	bytes := aRealFile file binaryReadStreamDo: [ :in | in upToEnd ]
]

{ #category : 'initialization' }
KSBenchmark >> initialize [

	super initialize.
	self file: ((KSRealFile inFolder: 'geospatial') detectMax: [ :each | each file size ])
]

{ #category : 'measuring' }
KSBenchmark >> millisecondsOf: aBlock [
	"Answer the median of several runs, each with a clean memory."

	| times |
	times := (1 to: self numberOfRuns) collect: [ :each |
			         Smalltalk garbageCollect.
			         aBlock timeToRun asMilliSeconds ].
	^ times sorted at: self numberOfRuns // 2 + 1
]

{ #category : 'measuring' }
KSBenchmark >> millisecondsWhenGenerated [

	^ file withGeneratedClassDo: [ :class | self millisecondsOf: [ class fromBytes: bytes ] ]
]

{ #category : 'measuring' }
KSBenchmark >> millisecondsWhenInterpreted [

	| description |
	description := file description.
	^ self millisecondsOf: [ description readBytes: bytes ]
]

{ #category : 'measuring' }
KSBenchmark >> millisecondsWhenInterpretedWithoutPlaces [

	| description |
	description := file description.
	^ self millisecondsOf: [
			  | stream |
			  stream := KSStream on: bytes.
			  stream session recordsPositions: false.
			  description readStream: stream ]
]

{ #category : 'accessing' }
KSBenchmark >> numberOfRuns [

	^ 5
]

{ #category : 'reporting' }
KSBenchmark >> report [

	^ String streamContents: [ :out |
			  out print: file.
			  out
				  << ', ';
				  print: bytes size;
				  << ' bytes';
				  cr.
			  {
				  ('interpreted' -> self millisecondsWhenInterpreted).
				  ('interpreted, without places' -> self millisecondsWhenInterpretedWithoutPlaces).
				  ('generated classes' -> self millisecondsWhenGenerated) } do: [ :each |
					  out
						  << each key;
						  << ': ';
						  print: each value;
						  << ' ms';
						  cr ] ]
]
