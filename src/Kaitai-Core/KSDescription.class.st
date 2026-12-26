"
I am a description of a binary format, ready to read data.

	png := KSDescription fromFile: 'formats/image/png.ksy'.
	struct := png readFile: 'logo.png'.
	struct valueAt: 'ihdr.width'

When something in the description is wrong I am not made: a KSDescriptionError tells what and where. #warnings has what works but could be better.
"
Class {
	#name : 'KSDescription',
	#superclass : 'Object',
	#instVars : [
		'type',
		'warnings'
	],
	#category : 'Kaitai-Core-Reading',
	#package : 'Kaitai-Core',
	#tag : 'Reading'
}

{ #category : 'loading' }
KSDescription class >> fromFile: aFileReference [
	"Load a description from a file, given as a file reference or as a path. Its imports are looked for in the folder of the file."

	^ self fromFile: aFileReference importPaths: #(  )
]

{ #category : 'loading' }
KSDescription class >> fromFile: aFileReference importPaths: aCollection [
	"Load a description that has imports such as `/common/dos_datetime`. They are looked for in the folders of aCollection."

	^ self with: (KSLoader new importPaths: aCollection) do: [ :loader | loader loadFile: aFileReference ]
]

{ #category : 'loading' }
KSDescription class >> fromString: aString [
	"Load a description from its text."

	^ self fromString: aString importPaths: #(  )
]

{ #category : 'loading' }
KSDescription class >> fromString: aString importPaths: aCollection [

	^ self with: (KSLoader new importPaths: aCollection) do: [ :loader | loader loadString: aString in: nil ]
]

{ #category : 'loading' }
KSDescription class >> with: aLoader do: aBlock [

	| type |
	type := aBlock value: aLoader.
	^ self new setType: type warnings: aLoader problems warnings
]

{ #category : 'writing' }
KSDescription >> build: values [

	^ self build: values arguments: #(  )
]

{ #category : 'writing' }
KSDescription >> build: values arguments: arguments [

	^ type newStruct ksBuild: values arguments: arguments
]

{ #category : 'evaluating' }
KSDescription >> evaluate: aString in: aStruct [
	"Answer the value of an expression of the description language, for a structure of the top-level type that was read before. A mistake in the expression is a KSDescriptionError.
	
	description evaluate: 'header.width * header.height' in: image"

	| problems expression |
	problems := KSProblemList new.
	expression := problems at: '/' in: nil do: [
			              (KSExpressionParser parse: aString)
				              resolveIn: (KSScope spec: type problems: problems);
				              yourself ].
	problems signalErrors.
	^ expression evaluateIn: aStruct
]

{ #category : 'accessing' }
KSDescription >> name [

	^ type name
]

{ #category : 'printing' }
KSDescription >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << type name << ')'
]

{ #category : 'reading' }
KSDescription >> readBytes: aByteArray [
	"Answer the structure in some bytes, or signal a KSReadError."

	^ self readStream: (KSStream on: aByteArray)
]

{ #category : 'reading' }
KSDescription >> readFile: aFileReference [
	"Answer the structure in a file, given as a file reference or as a path."

	^ self readStream: (KSStream onFile: aFileReference)
]

{ #category : 'reading' }
KSDescription >> readStream: aStream [
	"Answer the structure that starts at the place where a KSStream stands."

	^ self readStream: aStream arguments: #(  )
]

{ #category : 'reading' }
KSDescription >> readStream: aStream arguments: anArray [
	"Answer the structure of a description whose top-level type has parameters."

	^ type newStruct
		  ksArguments: anArray;
		  ksReadFrom: aStream;
		  yourself
]

{ #category : 'initialization' }
KSDescription >> setType: aTypeSpec warnings: aCollection [

	type := aTypeSpec.
	warnings := aCollection asArray
]

{ #category : 'accessing' }
KSDescription >> type [
	"Answer the KSTypeSpec of the top-level type."

	^ type
]

{ #category : 'accessing' }
KSDescription >> warnings [
	"Answer KSProblems about what works, but not everywhere or not as readers expect."

	^ warnings
]

{ #category : 'writing' }
KSDescription >> writeContract [
	"Describe inputs and unsupported branches without reading data or touching a destination."

	| contract builder |
	contract := KSWriteContract new.
	builder := KSWriteLayout new.
	type allSpecs do: [ :spec | contract addFields: (builder fieldsOf: spec) ].
	^ contract
]
