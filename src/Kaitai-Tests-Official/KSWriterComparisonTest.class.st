"
I replay the Python unittest inputs in both readers. Each result names the exact unittest ID. Run scripts/fetch-writer.sh first.

	KSWriterComparisonTest suite run
"
Class {
	#name : 'KSWriterComparisonTest',
	#superclass : 'TestCase',
	#instVars : [
		'generated'
	],
	#category : 'Kaitai-Tests-Official-Writing',
	#package : 'Kaitai-Tests-Official',
	#tag : 'Writing'
}

{ #category : 'running' }
KSWriterComparisonTest >> build: row type: type source: bytes [

	| input record |
	input := self input: (row at: 'values').
	(row at: 'format') = 'switch_manual_int_size' ifTrue: [ input := Dictionary newFrom: { ('chunks' -> { input }) } ].
	record := type newStruct ksBuild: input arguments: #(  ).
	(row at: 'format') = 'cast_to_top' ifTrue: [ (record at: 'header') ksDisable: 'header' ].
	((row at: 'id') endsWith: '_old_io') ifTrue: [
			self should: [ self read: bytes as: type ] raise: KSValidationError.
			record ksStream: (KSStream on: bytes) parent: nil root: record ].
	^ record
]

{ #category : 'running' }
KSWriterComparisonTest >> checkCase: row [

	| type bytes mode name |
	name := row at: 'format'.
	mode := row at: 'mode'.
	type := self typeFor: (KSDescription fromFile: (KSReferences format: name) importPaths: KSReferences importPaths).
	bytes := KSReferences tests / (row at: 'source') binaryReadStreamDo: [ :s | s upToEnd ].
	mode = 'skip' ifTrue: [
			self should: [ self read: bytes as: type ] raise: KSReadError.
			^ 'skip' ].
	mode = 'roundtrip' ifTrue: [ ^ self roundTrip: bytes type: type ].
	mode = 'edit' ifTrue: [ ^ self edit: (self read: bytes as: type) ].
	^ self manual: row type: type bytes: bytes
]

{ #category : 'running' }
KSWriterComparisonTest >> checkError: error row: row [

	| expected |
	expected := row at: 'raises'.
	self denyEmpty: error path.
	(expected beginsWith: 'Validation') ifTrue: [
			expected = 'ValidationExprError' ifTrue: [ expected := 'ValidationExpressionError' ].
			self assert: (error reason beginsWith: 'KS' , expected) description: error description ].
	expected = 'AttributeError' ifTrue: [ self assert: (error reason includesSubstring: 'missing') ].
	expected = 'EOFError' ifTrue: [
			row at: 'path' ifPresent: [ :path |
					self assert: error path equals: path.
					self assert: (error reason endsWith: (row at: 'capacity')) description: error description ].
			row
				at: 'position'
				ifPresent: [ :position |
				self assert: (error reason includesSubstring: ('at byte {1},' format: { position })) description: error description ].
			self
				assert: ((error reason includesSubstring: 'invalid size') or: [ error reason includesSubstring: 'exceeds size' ])
				description: error description ].
	self deny: (error reason includesSubstring: 'MessageNotUnderstood').
	row
		at: 'field'
		ifPresent: [ :name | self assert: ((error path findTokens: '.[]') includes: name) description: error description ]
]

{ #category : 'running' }
KSWriterComparisonTest >> compareGenerated: flag [

	| rows errors destination |
	generated := flag.
	rows := STONJSON fromString: (self directory / 'cases.json') contents.
	self assert: rows size equals: 406.
	self assert: (rows collect: [ :row | row at: 'id' ] as: Set) size equals: rows size.
	errors := OrderedCollection new.
	destination := self directory / (flag
		                ifTrue: [ 'generated.tsv' ]
		                ifFalse: [ 'interpreted.tsv' ]).
	destination
		ensureDelete;
		writeStreamDo: [ :out |
				rows do: [ :row |
							| id |
							id := row at: 'id'.
							[
								| result |
								result := self checkCase: row.
								out
									<< id;
									tab;
									<< result;
									lf ]
								on: Error , TestFailure
								do: [ :error |
										errors add: id -> error description.
										out
											<< id;
											tab;
											<< error description;
											lf ] ] ].
	self assertEmpty: errors
]

{ #category : 'accessing' }
KSWriterComparisonTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'running' }
KSWriterComparisonTest >> directory [

	^ KSReferences directory / 'writer'
]

{ #category : 'running' }
KSWriterComparisonTest >> edit: record [

	| part rest oldLength oldAverage text |
	part := record at: 'str2'.
	rest := part at: 'rest'.
	oldLength := part at: 'len_mod'.
	oldAverage := rest at: 'avg'.
	text := 'Kaitai Struct カ'.
	part
		at: 'str' put: text;
		at: 'len_orig' put: text utf8Encoded size + 3.
	rest
		at: 'byte0' put: 250;
		at: 'byte1' put: 68;
		at: 'byte2' put: 136.
	self deny: (part at: 'len_mod') equals: oldLength.
	self assert: (part at: 'len_mod') equals: text utf8Encoded size.
	self deny: (rest at: 'avg') equals: oldAverage.
	^ record ksBytes hex
]

{ #category : 'running' }
KSWriterComparisonTest >> input: value [

	value isArray ifTrue: [ ^ value collect: [ :each | self input: each ] ].
	value isDictionary ifFalse: [ ^ value ].
	value at: '$bytes' ifPresent: [ :array | ^ array asByteArray ].
	^ value collect: [ :each | self input: each ]
]

{ #category : 'running' }
KSWriterComparisonTest >> manual: row type: type bytes: bytes [

	| record block result |
	record := self build: row type: type source: bytes.
	block := [ record ksBytesOfSize: (row at: 'size' ifAbsent: [ nil ]) ].
	(row at: 'mode') = 'reject' ifTrue: [
			self should: block raise: KSConsistencyError withExceptionDo: [ :e | self checkError: e row: row ].
			^ 'reject' ].
	result := block value.
	row at: 'exact' ifPresent: [ :exact | self assert: result equals: exact asByteArray ].
	^ result hex
]

{ #category : 'running' }
KSWriterComparisonTest >> packageName [

	^ 'Kaitai-Scratch-WriteComparison'
]

{ #category : 'running' }
KSWriterComparisonTest >> read: bytes as: type [

	^ type newStruct
		  ksReadFrom: (KSStream on: bytes);
		  yourself
]

{ #category : 'running' }
KSWriterComparisonTest >> roundTrip: bytes type: type [

	| value expected result actual |
	value := self read: bytes as: type.
	expected := KSValueDump of: value.
	result := value ksBytes.
	actual := KSValueDump of: (self read: result as: type).
	self assert: actual equals: expected.
	^ result hex
]

{ #category : 'running' }
KSWriterComparisonTest >> tearDown [

	self packageOrganizer packageNamed: self packageName ifPresent: [ :package | package removeFromSystem ].
	super tearDown
]

{ #category : 'running' }
KSWriterComparisonTest >> testEarlyEofIsNotTheExpectedFailure [

	| row |
	row := (STONJSON fromString: (self directory / 'cases.json') contents) detect: [ :each |
		       (each at: 'id') endsWith: '.test_eof_exception_bits_be' ].
	row at: 'size' put: 0.
	#( true false ) do: [ :flag |
			generated := flag.
			self should: [ self checkCase: row ] raise: TestFailure ]
]

{ #category : 'running' }
KSWriterComparisonTest >> testGenerated [

	self compareGenerated: true
]

{ #category : 'running' }
KSWriterComparisonTest >> testInterpreted [

	self compareGenerated: false
]

{ #category : 'running' }
KSWriterComparisonTest >> testNestedOpaqueContract [

	| description class |
	description := KSDescription
		               fromFile: (KSReferences format: 'opaque_external_type_02_parent')
		               importPaths: KSReferences importPaths.
	generated := true.
	class := self typeFor: description.
	{
		description writeContract.
		class ksWriteContract } do: [ :contract |
		self assert: (contract fields includesKey: 'opaque_external_type_02_child/types/opaque_external_type_02_child_child/seq/0') ]
]

{ #category : 'running' }
KSWriterComparisonTest >> testOpaqueContract [

	| description class |
	description := KSDescription fromFile: (KSReferences format: 'opaque_external_type') importPaths: KSReferences importPaths.
	generated := true.
	class := self typeFor: description.
	{
		description writeContract.
		class ksWriteContract } do: [ :contract |
			self assertEmpty: contract limitations.
			self assert: (contract fields includesKey: 'hello_world/seq/0') ]
]

{ #category : 'running' }
KSWriterComparisonTest >> typeFor: description [

	^ generated
		  ifTrue: [
				  KSClassGenerator new
					  packageName: self packageName;
					  prefix: 'KSCompare';
					  generate: description ]
		  ifFalse: [ description type ]
]
