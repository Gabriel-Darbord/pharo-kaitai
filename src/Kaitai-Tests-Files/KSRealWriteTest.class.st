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
	expected ifNotNil: [
			expected isArray ifTrue: [ ^ self checkView: expected file: file read: read ].
			^ self should: read raise: expected ].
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

{ #category : 'tests' }
KSRealWriteTest >> checkView: expected file: file read: read [

	self
		should: [ read value valueAt: expected first ]
		raise: expected last
		withExceptionDo: [ :e | self assert: e path equals: expected second ].
	self assert: (file expected includes: expected first , ' = error').
	self should: [ read value ksBytes ] raise: KSConsistencyError withExceptionDo: [ :e |
			self assert: e path equals: expected second.
			self assert: (e reason beginsWith: expected last name) ]
]

{ #category : 'accessing' }
KSRealWriteTest >> defaultTimeLimit [

	^ 8 minutes
]

{ #category : 'tests' }
KSRealWriteTest >> failedPositions [

	| column |
	column := {
		          'root_page.cells[0].body'.
		          'root_page.cells[0].body.payload.column_contents[3].as_str'.
		          KSEvaluationError }.
	^ Dictionary newFrom: {
			  ('sqlite3-d94f4b99c88c' -> column).
			  ('sqlite3-6fa1cce13bbb' -> column).
			  ('pcf_font-06f927ae0c6c' -> {
				   'tables[0].body'.
				   'tables[0].body.props[71].ofs_name'.
				   KSEndOfStreamError }).
			  ('jpeg-360eb3ce6653' -> {
				   'segments[2].data.body.data.body.ifd0.fields[8].sub_ifd.next_ifd'.
				   'segments[2].data.body.data.body.ifd0.fields[8].sub_ifd.next_ifd.num_fields'.
				   KSEndOfStreamError }).
			  ('tga-1c65919a1482' -> {
				   'footer.ext_area'.
				   'footer.ext_area.author_name'.
				   KSEncodingError }) }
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
KSRealWriteTest >> failedViews [

	^ Dictionary newFrom: {
			  ('vfat-60aacdf576da' -> {
				   'root_dir'.
				   'root_dir.records[5].last_write_time.date.day'.
				   KSValidationLessThanError }).
			  ('lvm2-565f564cd35e' -> {
				   'pv.label.volume_header.data_area_descriptors[2].data'.
				   'pv.label.volume_header.data_area_descriptors[2].data'.
				   KSEncodingError }).
			  ('ttf-c7f3aec753c2' -> {
				   'directory_table[18].value'.
				   'directory_table[18].value.format20.glyph_names[0].length'.
				   KSEndOfStreamError }).
			  ('pcx-4406e81f6ea3' -> {
				   'palette_256'.
				   'palette_256.magic'.
				   KSValidationNotEqualError }).
			  ('s3m-db29976af449' -> {
				   'instruments[0].body'.
				   'instruments[0].body.magic'.
				   KSValidationNotEqualError }) }
]

{ #category : 'tests' }
KSRealWriteTest >> testRealWrites [

	| remaining |
	remaining := self failedReads.
	remaining addAll: self failedViews.
	remaining addAll: self failedPositions.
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
