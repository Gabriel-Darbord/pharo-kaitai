"
I write every readable file on the manifest in both paths and check the first differing offset. I pin failed reads separately.

	KSRealWriteTest suite run
"
Class {
	#name : 'KSRealWriteTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests-Files',
	#package : 'Kaitai-Tests-Files'
}

{ #category : 'tests' }
KSRealWriteTest >> check: file bytes: bytes expecting: expected using: type [

	| read output offset |
	read := [
		        type newStruct
			        ksReadFrom: (KSStream on: bytes);
			        yourself ].
	expected ifNotNil: [ ^ self should: read raise: expected ].
	output := read value ksBytes.
	self assert: output size equals: bytes size.
	output = bytes ifTrue: [ ^ self ].
	offset := (1 to: bytes size) detect: [ :i | (output at: i) ~= (bytes at: i) ].
	self fail: ('{1} offset {2} expected {3} got {4}' format: {
				 file name.
				 (offset - 1).
				 (bytes at: offset).
				 (output at: offset) })
]

{ #category : 'accessing' }
KSRealWriteTest >> defaultTimeLimit [

	^ 8 minutes
]

{ #category : 'tests' }
KSRealWriteTest >> failedReads [

	^ Dictionary newFrom: {
			  ('zip-e36d2ee9fbc4' -> KSEndOfStreamError).
			  ('zip-8266cd883b64' -> KSEndOfStreamError).
			  ('icc_4-ac2805b9e07b' -> KSValidationNotEqualError).
			  ('nitf-8f4862b01d5f' -> KSEncodingError).
			  ('nitf-01584fbbfdb4' -> KSValidationNotEqualError).
			  ('png-3cc9aa6b704c' -> KSValidationNotEqualError).
			  ('windows_evt_log-04e598ab18b5' -> KSEndOfStreamError).
			  ('fasttracker_xm_module-0eae2742c8a2' -> KSEndOfStreamError) }
]

{ #category : 'tests' }
KSRealWriteTest >> testRealWrites [

	| remaining |
	remaining := self failedReads.
	self assert: KSRealFile all size equals: 95.
	KSRealFile all do: [ :file |
			| expected bytes |
			expected := remaining removeKey: file name ifAbsent: [ nil ].
			bytes := file file binaryReadStreamDo: [ :s | s upToEnd ].
			self
				check: file
				bytes: bytes
				expecting: expected
				using: file description type.
			file withGeneratedClassDo: [ :class |
					self
						check: file
						bytes: bytes
						expecting: expected
						using: class ] ].
	self assertEmpty: remaining
]
