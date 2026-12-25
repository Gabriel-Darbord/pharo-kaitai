"
I make the tests of the package Kaitai-Tests-Official from the official tests of Kaitai Struct, which KSReferences finds. Nobody edits these tests by hand.

- Every specification in `spec/ks` becomes a method of KSOfficialTest.
- Every description in `formats` that has no specification becomes a method that loads it.
- Every description in `formats_err` becomes a method of KSOfficialRefusalTest.

What I leave out is in `leftOut`, with the reason.

```smalltalk
KSOfficialTestGenerator new generate
```
"
Class {
	#name : 'KSOfficialTestGenerator',
	#superclass : 'Object',
	#category : 'Kaitai-Conformance-Official',
	#package : 'Kaitai-Conformance',
	#tag : 'Official'
}

{ #category : 'private' }
KSOfficialTestGenerator >> add: aSource for: aCase to: methods [

	| selector |
	(self leftOut includesKey: aCase) ifTrue: [ ^ self ].
	selector := self selectorFor: (aCase copyAfterLast: $/).
	(methods includesKey: selector) ifTrue: [ ^ self error: 'Two cases make the method ' , selector ].
	methods at: selector put: aSource
]

{ #category : 'private' }
KSOfficialTestGenerator >> assertionOf: aDictionary [

	| actual |
	actual := 'value:' -> (self literal: (aDictionary at: 'actual')).
	aDictionary at: 'exception' ifPresent: [ :exception |
			^ {
				  actual.
				  ('failsWith:' -> (self errorClassFor: exception)) } ].
	^ {
		  actual.
		  ('is:' -> (self literal: (aDictionary at: 'expected'))) }
]

{ #category : 'generating' }
KSOfficialTestGenerator >> compile: methods in: aClass [

	methods keysAndValuesDo: [ :selector :source |
			(aClass includesSelector: selector) ifFalse: [ aClass compile: source classified: 'tests' ].
			(aClass sourceCodeAt: selector) = source ifFalse: [ aClass compile: source classified: 'tests' ] ].
	aClass selectors do: [ :each | (methods includesKey: each) ifFalse: [ aClass removeSelector: each ] ]
]

{ #category : 'accessing' }
KSOfficialTestGenerator >> corrections [
	"Answer the texts to replace in a specification, by its name. Each needs a reason.
	
	- switch_manual_int_size_eos: the specification looks for `chunk_body` inside `chunk`. In the description both are at the top. The official translator does not check it."

	^ { ('switch_manual_int_size_eos'
	   -> ('switch_manual_int_size_eos::chunk::chunk_body::' -> 'switch_manual_int_size_eos::chunk_body::')) } asDictionary
]

{ #category : 'private' }
KSOfficialTestGenerator >> errorClassFor: anException [
	"Answer the name of the KSReadError for an exception of the specifications, such as `ValidationNotEqualError<u1>`."

	| name |
	name := anException isString
		        ifTrue: [ anException ]
		        ifFalse: [ anException at: 'type' ].
	name := name copyUpTo: $<.
	name = 'ValidationExprError' ifTrue: [ name := 'ValidationExpressionError' ].
	^ 'KS' , name
]

{ #category : 'private' }
KSOfficialTestGenerator >> files: anExtension in: aFolder [

	^ (aFolder files select: [ :each | each extension = anExtension ]) sorted: [ :a :b | a basename < b basename ]
]

{ #category : 'generating' }
KSOfficialTestGenerator >> generate [
	"Compile all tests, and remove the ones that no official case has any more."

	self compile: self specificationMethods in: self testClass.
	self compile: self refusalMethods in: self refusalTestClass
]

{ #category : 'accessing' }
KSOfficialTestGenerator >> leftOut [
	"Answer the official cases that get no test, each with the reason."

	^ {
		  ('formats_err/expr_sizeof_value_dynamic3'
		   ->
		   'The case says no place, only `?`, and the official compiler stops with an internal error. KSExpressionTest has a test of the same mistake.').
		  ('formats_err/params_def_subtype_imported' -> 'It is a valid description, which other cases import.').
		  ('formats_err/params_def_top_imported' -> 'It is a valid description, which other cases import.') } asDictionary
]

{ #category : 'private' }
KSOfficialTestGenerator >> literal: aValue [
	"Answer the source of a text that holds an expression. YAML can read it as a number or as a boolean."

	aValue isString ifTrue: [ ^ aValue trim withInternalLineEndings printString ].
	^ aValue printString printString
]

{ #category : 'private' }
KSOfficialTestGenerator >> partialErrorIn: aString [
	"One specification expects an error and looks at what was read before it. The error stands in a comment, `# exception: EndOfStreamError`, because the language of the specifications cannot say both. Answer its name, or nil."

	^ (aString lines detect: [ :each | each beginsWith: '# exception: ' ] ifNone: [ ^ nil ]) allButFirst: '# exception: ' size
]

{ #category : 'private' }
KSOfficialTestGenerator >> placeIn: aLine [
	"Answer the path, or the line and the column, in `# name.ksy: /seq/0/id:` or in `# name.ksy:6:8:`."

	| place |
	((aLine beginsWith: '# ') and: [ (aLine endsWith: ':') and: [ aLine includesSubstring: '.ksy:' ] ]) ifFalse: [ ^ nil ].
	place := (aLine copyAfter: $:) allButLast trim.
	^ self placeOfCase: place
]

{ #category : 'private' }
KSOfficialTestGenerator >> placeOfCase: aString [
	"The official compiler writes the case of a `switch-on` as a part of its own syntax tree, such as `IntNum(42)`. We write what stands in the file."

	| parts last |
	parts := aString splitOn: $/.
	last := parts last.
	(last endsWith: ')') ifFalse: [ ^ aString ].
	last := (last beginsWith: 'Name(identifier(')
		        ifTrue: [ (last copyAfterLast: $() copyUpTo: $) ]
		        ifFalse: [
				        | text |
				        text := (last copyAfter: $() copyUpTo: $).
				        (last beginsWith: 'Str(')
					        ifTrue: [ String streamContents: [ :stream | stream << '"' << text << '"' ] ]
					        ifFalse: [ text ] ].
	^ '/' join: parts allButLast , { last }
]

{ #category : 'private' }
KSOfficialTestGenerator >> problemsIn: aString [
	"Answer the places in the comments at the start of a description, each with true for an error and false for a warning."

	| lines problems |
	lines := aString lines.
	problems := OrderedCollection new.
	1 to: lines size - 1 do: [ :index |
			| line place |
			line := lines at: index.
			place := self placeIn: line.
			place ifNotNil: [ problems add: place -> ((lines at: index + 1) includesSubstring: 'error:') ] ].
	^ problems
]

{ #category : 'generating' }
KSOfficialTestGenerator >> refusalMethods [
	"Answer the source of every method of KSOfficialRefusalTest by its selector."

	| methods |
	methods := OrderedDictionary new.
	(self files: 'ksy' in: KSReferences tests / 'formats_err') do: [ :file |
			| name |
			name := file basenameWithoutExtension.
			self
				add: (self sourceOfRefusal: name problems: (self problemsIn: file contents withUnixLineEndings))
				for: 'formats_err/' , name
				to: methods ].
	^ methods
]

{ #category : 'accessing' }
KSOfficialTestGenerator >> refusalTestClass [

	^ self class environment at: #KSOfficialRefusalTest
]

{ #category : 'private' }
KSOfficialTestGenerator >> selectorFor: aName [

	^ (String streamContents: [ :out |
			   out << 'test'.
			   (aName substrings: '_') do: [ :each | out << each capitalized ] ]) asSymbol
]

{ #category : 'private' }
KSOfficialTestGenerator >> sourceOf: aName do: aBlock [

	^ (OCParser parseMethod: (String streamContents: [ :out |
				    out
					    << (self selectorFor: aName);
					    cr;
					    cr.
				    aBlock value: out ])) formattedCode
]

{ #category : 'private' }
KSOfficialTestGenerator >> sourceOfRefusal: aName problems: associations [

	| errors |
	errors := associations select: [ :each | each value ].
	^ self sourceOf: aName do: [ :out |
			  self
				  write: {
						  ((errors ifEmpty: [ 'warn:' ] ifNotEmpty: [ 'refuse:' ]) -> aName printString).
						  ('at:' -> ((errors ifEmpty: [ associations ]) collect: [ :each | each key ] as: Array) printString) }
				  on: out ]
]

{ #category : 'private' }
KSOfficialTestGenerator >> sourceOfSpecification: aString [

	| specification partialError exception |
	specification := (KSYamlReader read: aString) value.
	partialError := self partialErrorIn: aString.
	exception := partialError ifNil: [ specification at: 'exception' ifAbsent: [ nil ] ].
	^ self sourceOf: (specification at: 'id') do: [ :out |
			  | start |
			  start := {
				           ((partialError ifNil: [ 'read:' ] ifNotNil: [ 'readPart:' ]) -> (specification at: 'id') printString).
				           ('from:' -> (specification at: 'data') printString) }.
			  exception ifNotNil: [ start := start copyWith: 'failsWith:' -> (self errorClassFor: exception) ].
			  self write: start on: out.
			  (specification at: 'asserts' ifAbsent: [ #(  ) ]) do: [ :each | self write: (self assertionOf: each) on: out ] ]
]

{ #category : 'generating' }
KSOfficialTestGenerator >> specificationMethods [
	"Answer the source of every method of KSOfficialTest by its selector."

	| methods specified |
	methods := OrderedDictionary new.
	specified := Set new.
	(self files: 'kst' in: KSReferences specifications) do: [ :file |
			specified add: file basenameWithoutExtension.
			self
				add: (self sourceOfSpecification: (self textOfSpecification: file))
				for: 'spec/' , file basenameWithoutExtension
				to: methods ].
	(self files: 'ksy' in: KSReferences formats) do: [ :file |
			| name |
			name := file basenameWithoutExtension.
			(specified includes: name) ifFalse: [
					self
						add: (self sourceOf: name do: [ :out | self write: { ('load:' -> name printString) } on: out ])
						for: 'formats/' , name
						to: methods ] ].
	^ methods
]

{ #category : 'accessing' }
KSOfficialTestGenerator >> testClass [

	^ self class environment at: #KSOfficialTest
]

{ #category : 'private' }
KSOfficialTestGenerator >> textOfSpecification: aFileReference [

	| text |
	text := aFileReference contents withUnixLineEndings.
	self corrections
		at: aFileReference basenameWithoutExtension
		ifPresent: [ :correction | text := text copyReplaceAll: correction key with: correction value ].
	^ text
]

{ #category : 'private' }
KSOfficialTestGenerator >> write: associations on: aStream [
	"Write a statement: a message to self, with the source of each argument."

	aStream << 'self'.
	associations do: [ :each | aStream << ' ' << each key << ' ' << each value ].
	aStream
		<< '.';
		cr
]
