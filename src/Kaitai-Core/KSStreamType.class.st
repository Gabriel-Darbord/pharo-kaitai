"
I am the type of `_io`.

	KSStreamType new memberNamed: 'eof'
"
Class {
	#name : 'KSStreamType',
	#superclass : 'KSType',
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'casts' }
KSStreamType >> castSelector [

	^ #castToStream:
]

{ #category : 'testing' }
KSStreamType >> isStreamType [

	^ true
]

{ #category : 'accessing' }
KSStreamType >> label [

	^ 'stream'
]

{ #category : 'members' }
KSStreamType >> memberNamed: aName [

	aName = 'eof' ifTrue: [ ^ KSMember send: #atEnd answering: KSBooleanType new ].
	aName = 'pos' ifTrue: [ ^ KSMember send: #position answering: KSIntegerType new ].
	aName = 'size' ifTrue: [ ^ KSMember operator: #sizeOf: answering: KSIntegerType new ].
	^ nil
]
