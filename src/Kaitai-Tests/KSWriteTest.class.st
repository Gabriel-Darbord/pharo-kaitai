"
I exercise checks and binary output. Run me with KSWriteTest suite run.
"
Class {
	#name : 'KSWriteTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'tests' }
KSWriteTest >> both: block [

	| d class |
	d := self sample.
	class := KSClassGenerator new
		         packageName: 'Kaitai-Scratch-Writing';
		         prefix: 'KSWriting';
		         generate: d.
	[
		block value: (d build: self values) value: (d readBytes: #[ 1 2 99 ]).
		block value: (class ksBuild: self values) value: (class fromBytes: #[ 1 2 99 ]) ] ensure: [ class package removeFromSystem ]
]

{ #category : 'tests' }
KSWriteTest >> sample [

	^ KSDescription fromString: 'meta: {id: pack}
seq:
 - {id: n, type: u1}
 - {id: items, type: "part(n)", repeat: expr, repeat-expr: n}
types:
 part:
  params:
   - {id: number, type: u1}
  seq:
   - {id: x, type: u1}
instances:
 total:
  value: items[0].x + n'
]

{ #category : 'tests' }
KSWriteTest >> testContract [

	| contract |
	contract := (KSDescription fromString: 'meta:
  id: sample
seq:
  - contents: ABC
  - id: data
    size: 2
    process: custom
instances:
  total:
    value: 2') writeContract.
	self assert: (contract fields at: 'sample/seq/0') equals: '_unnamed0 (fixed contents)'.
	self assert: (contract fields at: 'sample/instances/total') equals: 'computed, read only'.
	self assert: (contract limitations at: 'sample/seq/1') equals: 'no inverse for custom'
]

{ #category : 'tests' }
KSWriteTest >> testEdit [

	self both: [ :fresh :parsed |
			| copy |
			copy := parsed ksEditCopy.
			{
				copy.
				fresh } do: [ :each |
					| part |
					part := each valueAt: 'items[0]'.
					self assert: part ksRoot identicalTo: each.
					self assert: part ksParent identicalTo: each.
					self assert: part ksParameters equals: #( 1 ).
					self assert: (each at: 'total') equals: 3.
					part at: 'x' put: 5.
					self assert: (each at: 'total') equals: 6.
					self should: [ each at: 'total' put: 7 ] raise: KSConsistencyError ].
			self assert: (parsed at: 'total') equals: 3 ]
]

{ #category : 'tests' }
KSWriteTest >> values [

	^ Dictionary newFrom: {
			  ('n' -> 1).
			  ('items' -> { (Dictionary newFrom: { ('x' -> 2) }) }) }
]
