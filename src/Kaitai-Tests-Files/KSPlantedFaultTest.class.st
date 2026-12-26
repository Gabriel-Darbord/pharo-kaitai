"
I check the checks: the official tests and the comparison with real files must find a fault that KSPlantedFault puts into the reader.
"
Class {
	#name : 'KSPlantedFaultTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests-Files',
	#package : 'Kaitai-Tests-Files'
}

{ #category : 'running' }
KSPlantedFaultTest >> assert: aFault isFoundBy: aSelector [
	"The official test must fail, and so must a real file, in both ways of reading."

	{
		KSOfficialInterpreterTest.
		KSOfficialGeneratedTest } do: [ :each |
			self assert: (each run: aSelector) hasPassed.
			self deny: (aFault during: [ (each run: aSelector) hasPassed ]) ].
	self assert: (aFault during: [ KSRealFile all anySatisfy: [ :each | each differencesWhenInterpreted isNotEmpty ] ]).
	self assert: (aFault during: [ KSRealFile all anySatisfy: [ :each | each differencesWhenGenerated isNotEmpty ] ])
]

{ #category : 'tests' }
KSPlantedFaultTest >> testMethodIsPutBack [

	| method |
	method := KSStream >> #readBitsBe:.
	self assert: (KSPlantedFault wrongBitOrder during: [ (KSStream on: #[ 1 ]) readBitsBe: 1 ]) equals: 1.
	self assert: ((KSStream on: #[ 1 ]) readBitsBe: 1) equals: 0.
	self assert: KSStream >> #readBitsBe: identicalTo: method
]

{ #category : 'tests' }
KSPlantedFaultTest >> testReusedRawSubstream [

	| record fault |
	record := (KSDescription fromFile: (KSReferences format: 'process_to_user')) readFile: (KSReferences data: 'process_rotate.bin').
	(record at: 'buf1') at: 'str' put: 'World'.
	fault := KSPlantedFault in: KSWriter at: #inverse:reader:of:original: do: [ :writer :args :method | args last ].
	record ksCheck.
	fault during: [ self should: [ record ksBytes ] raise: KSConsistencyError ]
]

{ #category : 'tests' }
KSPlantedFaultTest >> testReversedWriteBits [

	| record fault |
	record := (KSDescription fromString: 'meta: {id: order}
seq:
 - {id: tag, type: b3be}') build: (Dictionary newFrom: { ('tag' -> 5) }).
	fault := KSPlantedFault in: KSWriteBuffer at: #bits:width:big: do: [ :buffer :args :method |
			         method valueWithReceiver: buffer arguments: {
					         args first.
					         args second.
					         args third not } ].
	self assert: record ksBytes equals: #[ 160 ].
	fault during: [ self should: [ record ksBytes ] raise: KSConsistencyError ]
]

{ #category : 'tests' }
KSPlantedFaultTest >> testStaleLength [

	| original fault edited |
	original := (KSDescription fromFile: (KSReferences format: 'expr_2')) readFile: (KSReferences data: 'str_encodings.bin').
	fault := KSPlantedFault in: KSStruct at: #ksChanged do: [ :struct :args :method | struct ].
	edited := [
		          | candidate part |
		          candidate := original ksEditCopy.
		          part := candidate at: 'str2'.
		          part at: 'len_mod'.
		          part
			          at: 'len_orig' put: 4;
			          at: 'str' put: 'A'.
		          candidate ].
	edited value ksCheck.
	self should: [ (fault during: edited) ksBytes ] raise: KSConsistencyError
]

{ #category : 'tests' }
KSPlantedFaultTest >> testTerminatorThatStays [

	self assert: KSPlantedFault terminatorThatStays isFoundBy: #testTermStrz
]

{ #category : 'tests' }
KSPlantedFaultTest >> testWrongBitOrder [

	self assert: KSPlantedFault wrongBitOrder isFoundBy: #testBitsSimple
]

{ #category : 'tests' }
KSPlantedFaultTest >> testWrongParent [

	self assert: KSPlantedFault wrongParent isFoundBy: #testNavParent2
]
