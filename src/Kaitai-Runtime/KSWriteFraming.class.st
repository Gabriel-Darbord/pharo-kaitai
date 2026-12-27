"
I track variable field lengths while a writer stages a record. A positioned field can extend a child after its parent has reserved space. I remember the resulting lengths for the next pass.

	KSWriteFraming new beginPass; isStable
"
Class {
	#name : 'KSWriteFraming',
	#superclass : 'Object',
	#instVars : [
		'lengths',
		'required',
		'omissions',
		'retry',
		'failure',
		'counts',
		'committed'
	],
	#category : 'Kaitai-Runtime-Writing',
	#package : 'Kaitai-Runtime',
	#tag : 'Writing'
}

{ #category : 'writing' }
KSWriteFraming >> beginPass [

	retry := false.
	committed := false.
	failure := nil.
	counts := IdentityDictionary new.
	omissions := Dictionary new
]

{ #category : 'writing' }
KSWriteFraming >> canEndWithoutTerminator: reader bytes: bytes of: struct on: buffer [

	(reader at: #required) ifTrue: [ ^ false ].
	buffer remaining ifNotNil: [ :left | ^ left = bytes size ].
	(reader at: #include) ifTrue: [ ^ (bytes endsWith: (reader at: #term)) not ].
	(struct ksWasUnterminated and: [ (required includes: struct ksPath) not ]) ifFalse: [ ^ false ].
	omissions at: struct ksPath put: buffer -> (buffer position + bytes size).
	^ true
]

{ #category : 'writing' }
KSWriteFraming >> check: block of: struct at: field [
	"Never report a conflict or a validation against a provisional cursor. Keep the first error for a stable pass."

	failure ifNotNil: [ ^ self ].
	block
		on: Error
		do: [ :error |
				(lengths isEmpty and: [ omissions isEmpty ]) ifTrue: [ error pass ].
				failure := KSConsistencyError new
					           path: struct ksPath location: (field at: #location) reason: error description;
					           yourself ]
]

{ #category : 'writing' }
KSWriteFraming >> commitCounts [
	"Only publish counts observed in a successful layout."

	committed := true.
	counts keysAndValuesDo: [ :contents :size | contents writtenSize: size ]
]

{ #category : 'testing' }
KSWriteFraming >> committed [

	^ committed
]

{ #category : 'writing' }
KSWriteFraming >> delimitedLength: length reader: reader [

	| size term |
	size := length.
	term := (reader at: #term) size.
	(reader at: #include) ifFalse: [ size := size + term ].
	(reader at: #consume) ifFalse: [ size := size - term ].
	^ size
]

{ #category : 'writing' }
KSWriteFraming >> fits: struct length: length reader: reader omit: omit [

	| reserved actual path |
	lengths ifEmpty: [ ^ true ].
	path := struct ksPath.
	reserved := lengths at: path ifAbsent: [ ^ true ].
	actual := omit
		          ifTrue: [ length ]
		          ifFalse: [ self delimitedLength: length reader: reader ].
	actual = reserved ifTrue: [ ^ true ].
	lengths at: path put: actual.
	retry := true.
	^ false
]

{ #category : 'initialization' }
KSWriteFraming >> initialize [

	super initialize.
	lengths := Dictionary new.
	required := Set new
]

{ #category : 'writing' }
KSWriteFraming >> isStable [
	"An optional terminator can only stay absent at the final end of the stream."

	omissions keysAndValuesDo: [ :path :point |
			point key extent > point value ifTrue: [
					required add: path.
					retry := true ] ].
	retry ifTrue: [ ^ false ].
	failure ifNotNil: [ failure signal ].
	^ true
]

{ #category : 'writing' }
KSWriteFraming >> remember: contents size: size [

	counts at: contents put: size
]

{ #category : 'writing' }
KSWriteFraming >> reservedFor: struct length: length reader: reader on: buffer [

	^ lengths at: struct ksPath ifAbsentPut: [
			  ((reader at: #required) not and: [ struct ksWasUnterminated or: [ buffer remaining = length ] ])
				  ifTrue: [ length ]
				  ifFalse: [ self delimitedLength: length reader: reader ] ]
]

{ #category : 'writing' }
KSWriteFraming >> stage: block [
	"A later positioned write can change the cursor used by an earlier field. Keep staging the instances needed to settle its size."

	(lengths isEmpty and: [ omissions isEmpty ]) ifTrue: [ ^ block value ].
	block
		on: KSConsistencyError
		do: [ :error | failure ifNil: [ failure := error ] ]
]
