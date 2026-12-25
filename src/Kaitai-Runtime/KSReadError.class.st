"
I am an error found while data is read. I say which field was being read, as a path from the top-level structure, and at which offset.

	[ description readBytes: #[ 1 2 3 ] ]
		on: KSReadError
		do: [ :error | error path -> error offset ]    ""'chunks[2].body.width' -> 3""

The offset counts from the start of the data. When the field lies in data that a `process` has produced, there is no such place: the offset then counts from the start of that produced data, and #isUnpacked answers true.

#struct answers the structure whose field failed. Its other fields hold what was read before, which helps to find out why.
"
Class {
	#name : 'KSReadError',
	#superclass : 'KSError',
	#instVars : [
		'problem',
		'offset',
		'isUnpacked',
		'path',
		'struct'
	],
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}

{ #category : 'instance creation' }
KSReadError class >> from: anError [
	"Answer the error to report for anError, which stopped a read, or nil when it is none that data can cause.
	Expressions of a description are not guarded one by one: a field that is not there answers nil, and the message sent to nil is what tells. In the same way a generated class does not understand the field of another type, when a cast claims that type."

	(anError isKindOf: self) ifTrue: [ ^ anError ].
	(anError isKindOf: ZeroDivide) ifTrue: [ ^ KSEvaluationError new problem: 'division by zero' ].
	(anError isKindOf: NonBooleanReceiver) ifTrue: [ ^ self newForMissingField ].
	(anError isKindOf: MessageNotUnderstood) ifFalse: [ ^ nil ].
	anError receiver ifNil: [ ^ self newForMissingField ].
	^ (anError receiver isKindOf: KSGeneratedStruct) ifTrue: [
			  KSEvaluationError new problem: (String streamContents: [ :stream |
					   stream << 'the type ' << anError receiver ksTypeName << ' has no field for ' << anError message selector ]) ]
]

{ #category : 'instance creation' }
KSReadError class >> newForMissingField [

	^ KSEvaluationError new problem: 'an expression uses a field that is not there'
]

{ #category : 'signaling' }
KSReadError class >> signal: aString [

	^ self new
		  problem: aString;
		  signal
]

{ #category : 'initialization' }
KSReadError >> initialize [

	super initialize.
	problem := ''.
	path := ''.
	isUnpacked := false
]

{ #category : 'testing' }
KSReadError >> isUnpacked [
	"Answer whether the offset counts from the start of data that a `process` has produced."

	^ isUnpacked
]

{ #category : 'accessing' }
KSReadError >> messageText [
	"Answer the problem, with the field and the offset as soon as they are known."

	^ String streamContents: [ :out |
			  out << self problem.
			  path ifNotEmpty: [ out << ', in ' << (path truncateWithElipsisTo: 200) ].
			  offset ifNotNil: [
					  out << ', at offset '.
					  out print: offset.
					  isUnpacked ifTrue: [ out << ' of the unpacked data' ] ] ]
]

{ #category : 'accessing' }
KSReadError >> offset [
	"Answer the offset in the data, in bytes, where the read stopped, or nil when it is not known."

	^ offset
]

{ #category : 'accessing' }
KSReadError >> path [
	"Answer the path of the field that was being read, such as 'chunks[2].body.width'."

	^ path
]

{ #category : 'building' }
KSReadError >> placeInStream: aStream [
	"Take my offset from the stream being read, unless I know it already."

	offset ifNotNil: [ ^ self ].
	offset := aStream offset.
	isUnpacked := aStream isUnpacked
]

{ #category : 'building' }
KSReadError >> placeInStruct: aStruct [
	"Take my path from the structure being read, unless I know it already. Its state changes as soon as the read is given up."

	struct ifNotNil: [ ^ self ].
	aStruct ifNil: [ ^ self ].
	struct := aStruct.
	path := aStruct ksPath.
	aStruct ksKeepPart.
	self placeInStream: aStruct ksStream
]

{ #category : 'accessing' }
KSReadError >> problem [
	"Answer what is wrong, without the place."

	^ problem
]

{ #category : 'accessing' }
KSReadError >> problem: aString [

	problem := aString
]

{ #category : 'accessing' }
KSReadError >> struct [
	"Answer the structure whose field failed, or nil when no structure was being read."

	^ struct
]

{ #category : 'accessing' }
KSReadError >> topStruct [
	"Answer the top-level structure, with everything that was read before the error, or nil when no structure was being read."

	| top |
	top := struct ifNil: [ ^ nil ].
	[ top ksOwner isNil ] whileFalse: [ top := top ksOwner ].
	^ top
]
