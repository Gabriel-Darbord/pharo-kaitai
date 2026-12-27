"
I use the checked writer to show changed fields and byte offsets. I limit the visible changes to keep large records inspectable.

	KSWritePreview new textFor: record
"
Class {
	#name : 'KSWritePreview',
	#superclass : 'KSWriter',
	#instVars : [
		'fields',
		'before'
	],
	#category : 'Kaitai-Inspector',
	#package : 'Kaitai-Inspector'
}

{ #category : 'writing' }
KSWritePreview >> absent: field of: struct [

	| old |
	super absent: field of: struct.
	(before isNil or: [ fields size >= 256 ]) ifTrue: [ ^ self ].
	old := [ before valueAt: struct ksPath ]
		       on: Error
		       do: [ :ignored | nil ].
	old ifNotNil: [ fields add: struct ksPath ]
]

{ #category : 'writing' }
KSWritePreview >> addedOrShortened: item at: path [

	| old |
	before ifNil: [ ^ false ].
	old := [ before valueAt: path ]
		       on: Error
		       do: [ :ignored | ^ false ].
	^ old isNil or: [ item isCollection and: [ old isCollection and: [ old size > item size ] ] ]
]

{ #category : 'writing' }
KSWritePreview >> attempt: root size: length [

	fields := OrderedCollection new.
	^ super attempt: root size: length
]

{ #category : 'writing' }
KSWritePreview >> changesFrom: original to: output on: out [

	| count |
	count := 0.
	1 to: (original size max: output size) do: [ :index |
			| a b |
			a := original at: index ifAbsent: [ nil ].
			b := output at: index ifAbsent: [ nil ].
			a = b ifFalse: [
					count := count + 1.
					count > 256 ifTrue: [
							out << 'More changes...'.
							^ self ].
					out
						print: index - 1;
						tab;
						<< (self hex: a);
						tab;
						<< (self hex: b);
						cr ] ].
	count = 0 ifTrue: [ out << 'No changes' ]
]

{ #category : 'writing' }
KSWritePreview >> field: field value: value of: struct on: buffer [

	super
		field: field
		value: value
		of: struct
		on: buffer.
	((field includesKey: #repeat) and: [ fields size < 256 and: [ self addedOrShortened: value at: struct ksPath ] ]) ifTrue: [
		fields add: struct ksPath ]
]

{ #category : 'writing' }
KSWritePreview >> hex: byte [

	^ byte ifNil: [ '--' ] ifNotNil: [ byte printPaddedWith: $0 to: 2 base: 16 ]
]

{ #category : 'writing' }
KSWritePreview >> item: item field: field of: struct on: buffer [

	| start |
	start := buffer changes.
	super
		item: item
		field: field
		of: struct
		on: buffer.
	(fields size < 256 and: [ buffer changes ~= start or: [ self addedOrShortened: item at: struct ksPath ] ]) ifTrue: [
		fields add: struct ksPath ]
]

{ #category : 'writing' }
KSWritePreview >> textFor: record [

	| original output |
	record ksStream size > 67108864 ifTrue: [ ^ 'source exceeds write limit' ].
	original := record ksStream contents.
	output := [
		          before := (record ksIsFresh or: [ record ksOwner isNotNil ]) ifFalse: [ record ksEditCopy ].
		          self bytesOf: record size: nil ]
		          on: Error
		          do: [ :error | ^ error description ].
	^ String streamContents: [ :out |
			  out
				  << 'Fields';
				  cr.
			  fields do: [ :path |
					  out
						  << path;
						  cr ].
			  out
				  cr;
				  << 'Byte offset    Before    After';
				  cr.
			  self changesFrom: original to: output on: out ]
]
