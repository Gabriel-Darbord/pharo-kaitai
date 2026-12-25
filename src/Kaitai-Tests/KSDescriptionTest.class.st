"
I check that a mistake in a description is found when it is loaded, with its path and what was expected.
"
Class {
	#name : 'KSDescriptionTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'running' }
KSDescriptionTest >> assert: aString isRefusedAt: aPath saying: aText [

	self should: [ KSDescription fromString: aString ] raise: KSDescriptionError withExceptionDo: [ :error |
			| problem |
			problem := error problems first.
			self assert: problem path equals: aPath.
			self assert: (problem text includesSubstring: aText) description: problem text ]
]

{ #category : 'tests' }
KSDescriptionTest >> testAllProblemsAreTold [

	self
		should: [
				KSDescription fromString: 'meta: {id: a}
seq:
  - {id: x, type: one}
  - {id: y, type: two}' ]
		raise: KSDescriptionError
		withExceptionDo: [ :error |
		self assert: (error problems collect: [ :each | each path ] as: Array) equals: #( '/seq/0/type' '/seq/1/type' ) ]
]

{ #category : 'tests' }
KSDescriptionTest >> testEvaluate [

	| description struct |
	description := KSDescription fromString: 'meta: {id: a}
seq:
  - {id: x, type: u1}'.
	struct := description readBytes: #[ 7 ].
	self assert: (description evaluate: 'x * 6' in: struct) equals: 42.
	self should: [ description evaluate: 'y' in: struct ] raise: KSDescriptionError
]

{ #category : 'tests' }
KSDescriptionTest >> testImportFromMemory [
	"An import is looked for beside the file, and those that start with a slash in the import paths."

	| root struct |
	root := FileSystem memory root.
	(root / 'own' / 'main.ksy') ensureCreateFile writeStreamDo: [ :out |
			out << 'meta: {id: main, imports: [near, /far/away]}
seq:
  - {id: a, type: near}
  - {id: b, type: away}' ].
	(root / 'own' / 'near.ksy') ensureCreateFile writeStreamDo: [ :out |
			out << 'meta: {id: near}
seq:
  - {id: n, type: u1}' ].
	(root / 'library' / 'far' / 'away.ksy') ensureCreateFile writeStreamDo: [ :out |
			out << 'meta: {id: away}
seq:
  - {id: n, type: u1}' ].
	struct := (KSDescription fromFile: root / 'own' / 'main.ksy' importPaths: { (root / 'library') }) readBytes: #[ 1 2 ].
	self assert: (struct valueAt: 'a.n') equals: 1.
	self assert: (struct valueAt: 'b.n') equals: 2
]

{ #category : 'tests' }
KSDescriptionTest >> testMissingByteOrder [

	self
		assert: 'meta: {id: a}
seq:
  - {id: x, type: u2}'
		isRefusedAt: '/seq/0/type'
		saying: 'endian'
]

{ #category : 'tests' }
KSDescriptionTest >> testMissingImport [

	self
		assert: 'meta:
  id: a
  imports: [nowhere]'
		isRefusedAt: '/meta/imports/0'
		saying: 'nowhere'
]

{ #category : 'tests' }
KSDescriptionTest >> testMistakeInAnExpression [

	self
		assert: 'meta: {id: a}
seq:
  - {id: x, size: len}'
		isRefusedAt: '/seq/0/size'
		saying: 'len'
]

{ #category : 'tests' }
KSDescriptionTest >> testOpaqueTypeWithoutAClass [
	"A description may name a type written in Pharo. That it is missing is found when the data is read."

	| description |
	description := KSDescription fromString: 'meta: {id: a, ks-opaque-types: true}
seq:
  - {id: x, type: written_by_nobody}'.
	self should: [ description readBytes: #[ 1 ] ] raise: KSReadError
]

{ #category : 'tests' }
KSDescriptionTest >> testOpaqueTypesMustBeAllowed [

	self
		assert: 'meta: {id: a}
seq:
  - {id: x, type: official_hello}'
		isRefusedAt: '/seq/0/type'
		saying: 'official_hello'
]

{ #category : 'tests' }
KSDescriptionTest >> testPharoClassesAreNoOpaqueTypes [
	"The name of a type only finds the subclasses of KSStruct that allow it."

	| description |
	description := KSDescription fromString: 'meta: {id: a, ks-opaque-types: true}
seq:
  - {id: x, type: smalltalk_image}'.
	self should: [ description readBytes: #[ 1 ] ] raise: KSReadError
]

{ #category : 'tests' }
KSDescriptionTest >> testSizeMustBeAnInteger [

	self
		assert: 'meta: {id: a}
seq:
  - {id: x, size: ''"4"''}'
		isRefusedAt: '/seq/0/size'
		saying: 'integer'
]

{ #category : 'tests' }
KSDescriptionTest >> testTextIsNoYaml [

	self
		should: [ KSDescription fromString: 'meta: {id: a' ]
		raise: KSDescriptionError
		withExceptionDo: [ :error | self assert: error problems first line equals: 1 ]
]

{ #category : 'tests' }
KSDescriptionTest >> testUnknownEnum [

	self
		assert: 'meta: {id: a}
seq:
  - {id: x, type: u1, enum: other}'
		isRefusedAt: '/seq/0/enum'
		saying: 'other'
]

{ #category : 'tests' }
KSDescriptionTest >> testUnknownKey [

	self
		assert: 'meta: {id: a}
seq:
  - {id: x, type: u1, sise: 3}'
		isRefusedAt: '/seq/0/sise'
		saying: 'expected'
]

{ #category : 'tests' }
KSDescriptionTest >> testUnknownType [

	self
		assert: 'meta: {id: a}
seq:
  - {id: x, type: other}'
		isRefusedAt: '/seq/0/type'
		saying: 'other'
]

{ #category : 'tests' }
KSDescriptionTest >> testWarnings [

	| description |
	description := KSDescription fromString: 'meta: {id: a}
seq:
  - {id: x, type: str, size: 1, encoding: utf-8}'.
	self assert: (description warnings collect: [ :each | each path ]) equals: #( '/seq/0/encoding' )
]
