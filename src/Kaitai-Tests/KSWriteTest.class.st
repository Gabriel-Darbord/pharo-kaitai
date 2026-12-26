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
