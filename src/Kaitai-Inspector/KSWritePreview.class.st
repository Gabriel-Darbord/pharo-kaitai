"
I use the checked writer to show changed fields and byte offsets. I limit the visible changes to keep large records inspectable.

	KSWritePreview new textFor: record
"
Class {
	#name : 'KSWritePreview',
	#superclass : 'KSWriter',
	#instVars : [
		'fields'
	],
	#category : 'Kaitai-Inspector',
	#package : 'Kaitai-Inspector'
}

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
KSWritePreview >> hex: byte [

	^ byte ifNil: [ '--' ] ifNotNil: [ byte printPaddedWith: $0 to: 2 base: 16 ]
]

{ #category : 'writing' }
KSWritePreview >> item: item field: field of: struct on: buffer [

	| start |
	start := buffer cursor // 8 + 1.
	super
		item: item
		field: field
		of: struct
		on: buffer.
	(fields size < 256 and: [ buffer differsFrom: start ]) ifTrue: [ fields add: struct ksPath ]
]

{ #category : 'writing' }
KSWritePreview >> textFor: record [

	| original output |
	fields := OrderedCollection new.
	original := record ksStream contents.
	output := [ self bytesOf: record size: nil ]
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
