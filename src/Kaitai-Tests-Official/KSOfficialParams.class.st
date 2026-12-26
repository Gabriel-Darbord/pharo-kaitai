"
I supply the opaque params_def layout from the upstream test checkout.

	KSStruct named: 'params_def'
"
Class {
	#name : 'KSOfficialParams',
	#superclass : 'KSInterpretedStruct',
	#category : 'Kaitai-Tests-Official-Support',
	#package : 'Kaitai-Tests-Official',
	#tag : 'Support'
}

{ #category : 'description' }
KSOfficialParams class >> ksyId [

	^ 'params_def'
]

{ #category : 'initialization' }
KSOfficialParams >> initialize [

	super initialize.
	self setType: (KSDescription fromFile: (KSReferences format: self class ksyId)) type
]
