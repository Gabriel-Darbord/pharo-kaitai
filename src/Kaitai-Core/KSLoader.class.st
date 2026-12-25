"
I load a description with all it imports.

	KSLoader new
		importPaths: { 'formats' asFileReference };
		loadFile: 'formats/image/png.ksy' asFileReference

An import such as `/common/bytes_with_io` is looked for in my import paths, any other in the folder of the file that has it. I only read files whose name ends with .ksy.

specs has all top-level types of the load by name: this is where the types of other files are found.
"
Class {
	#name : 'KSLoader',
	#superclass : 'Object',
	#instVars : [
		'importPaths',
		'problems',
		'specs',
		'loadedFiles',
		'tops'
	],
	#category : 'Kaitai-Core-Loading',
	#package : 'Kaitai-Core',
	#tag : 'Loading'
}

{ #category : 'importing' }
KSLoader >> fileFor: aName in: aFolder [
	"Answer the file an import names, or nil."

	| folders path |
	path := (aName beginsWith: '/')
		        ifTrue: [ aName allButFirst ]
		        ifFalse: [ aName ].
	folders := (aName beginsWith: '/')
		           ifTrue: [ importPaths ]
		           ifFalse: [ aFolder ifNil: [ #(  ) ] ifNotNil: [ { aFolder } ] ].
	folders do: [ :each |
			| file |
			file := each asFileReference resolve: (RelativePath from: path , '.ksy').
			file isFile ifTrue: [ ^ file ] ].
	^ nil
]

{ #category : 'loading' }
KSLoader >> finish: aTypeSpec [
	"All files are read. Find what the names stand for, then compute the types of all expressions."

	| types |
	problems signalErrors.
	types := tops flatCollect: [ :each | each allTypes ].
	types do: [ :each | each linkWith: problems ].
	problems signalErrors.
	types do: [ :each | each checkWith: problems ].
	problems signalErrors.
	types do: [ :each | each fields do: [ :field | field reportNameTo: problems ] ].
	^ aTypeSpec
]

{ #category : 'importing' }
KSLoader >> import: aSection in: aFolder [

	| name file |
	name := aSection text.
	file := self fileFor: name in: aFolder.
	file ifNil: [
			^ problems add: (KSProblem
					   error: (String streamContents: [ :stream |
								    stream << 'there is no file ' << name << '.ksy ' << ((name beginsWith: '/')
									     ifTrue: [ 'in the import paths' ]
									     ifFalse: [ 'beside this one' ]) ])
					   at: aSection path
					   in: aSection fileName) ].
	loadedFiles at: file canonicalize fullName ifAbsent: [ self specFromFile: file ]
]

{ #category : 'accessing' }
KSLoader >> importPaths [

	^ importPaths
]

{ #category : 'accessing' }
KSLoader >> importPaths: aCollection [
	"Take the folders where imports that start with `/` are looked for, one after the other."

	importPaths := aCollection collect: [ :each | each asFileReference ]
]

{ #category : 'initialization' }
KSLoader >> initialize [

	super initialize.
	importPaths := #(  ).
	problems := KSProblemList new.
	specs := Dictionary new.
	loadedFiles := Dictionary new.
	tops := OrderedCollection new
]

{ #category : 'loading' }
KSLoader >> loadFile: aFileReference [
	"Answer the KSTypeSpec of a file, or signal a KSDescriptionError with all the problems."

	^ self finish: (self specFromFile: aFileReference asFileReference)
]

{ #category : 'loading' }
KSLoader >> loadString: aString in: aFileReference [
	"Answer the KSTypeSpec of a description given as a text. Its imports are looked for in the folder aFileReference, which may be nil."

	^ self finish: (self specFromString: aString named: nil in: aFileReference)
]

{ #category : 'accessing' }
KSLoader >> problems [

	^ problems
]

{ #category : 'loading' }
KSLoader >> readYaml: aString in: aFileName [

	^ [ KSSection on: (KSYamlReader read: aString) in: aFileName problems: problems ]
		  on: KSYamlError
		  do: [ :error |
				  problems add: ((KSProblem error: error problem at: nil in: aFileName)
						   line: error line column: error column;
						   yourself).
				  nil ]
]

{ #category : 'loading' }
KSLoader >> specFromFile: aFileReference [

	| text |
	text := [ (aFileReference binaryReadStreamDo: [ :in | in upToEnd ]) utf8Decoded ]
		        on: ZnCharacterEncodingError
		        do: [
				        problems add: (KSProblem error: 'expected a text in UTF-8' at: '/' in: aFileReference basename).
				        ^ nil ].
	^ self specFromString: text named: aFileReference in: aFileReference parent
]

{ #category : 'loading' }
KSLoader >> specFromString: aString named: aFileReference in: aFolder [

	| builder section spec |
	section := (self readYaml: aString in: (aFileReference ifNotNil: [ aFileReference basename ])) ifNil: [ ^ nil ].
	builder := KSDescriptionBuilder library: specs problems: problems.
	spec := (builder build: section) ifNil: [ ^ nil ].
	aFileReference ifNotNil: [ loadedFiles at: aFileReference canonicalize fullName put: spec ].
	tops add: spec.
	specs at: spec name ifAbsentPut: [ spec ].
	builder imports do: [ :each | self import: each in: aFolder ].
	^ spec
]
