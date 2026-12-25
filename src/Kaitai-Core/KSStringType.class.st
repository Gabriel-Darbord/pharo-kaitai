"
I am the type of texts.

	KSStringType new memberNamed: 'length'
"
Class {
	#name : 'KSStringType',
	#superclass : 'KSType',
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'comparing' }
KSStringType >> canCompare: aType with: anOperator [

	^ aType isStringType
]

{ #category : 'casts' }
KSStringType >> castSelector [

	^ #castToString:
]

{ #category : 'testing' }
KSStringType >> isStringType [

	^ true
]

{ #category : 'accessing' }
KSStringType >> label [

	^ 'text'
]

{ #category : 'members' }
KSStringType >> memberNamed: aName [

	aName = 'length' ifTrue: [ ^ KSMember operator: #sizeOf: answering: KSIntegerType new ].
	aName = 'reverse' ifTrue: [ ^ KSMember operator: #reverse: answering: self ].
	aName = 'to_i' ifTrue: [
			^ KSMember
				  operator: #integerFrom:radix:
				  arguments: { KSIntegerType new }
				  defaults: { (KSLiteral value: 10) }
				  answering: KSIntegerType new ].
	aName = 'substring' ifTrue: [
			^ KSMember
				  operator: #substringOf:from:to:
				  arguments: {
						  KSIntegerType new.
						  KSIntegerType new }
				  answering: self ].
	^ nil
]
