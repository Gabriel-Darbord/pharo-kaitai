"
I am the type of byte arrays.

	KSBytesType new memberNamed: 'to_s'
"
Class {
	#name : 'KSBytesType',
	#superclass : 'KSType',
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'comparing' }
KSBytesType >> canCompare: aType with: anOperator [

	^ aType isBytesType
]

{ #category : 'casts' }
KSBytesType >> castSelector [

	^ #castToBytes:
]

{ #category : 'accessing' }
KSBytesType >> elementType [

	^ KSIntegerType byte
]

{ #category : 'testing' }
KSBytesType >> isBytesType [

	^ true
]

{ #category : 'accessing' }
KSBytesType >> label [

	^ 'byte array'
]

{ #category : 'members' }
KSBytesType >> memberNamed: aName [

	aName = 'to_s' ifTrue: [
		^ (KSMember operator: #textFrom:encoding: arguments: { KSStringType new } answering: KSStringType new) beLiteral ].
	aName = 'length' ifTrue: [ ^ KSMember operator: #sizeOf: answering: KSIntegerType new ].
	^ KSMember forElementsNamed: aName type: self elementType
]
