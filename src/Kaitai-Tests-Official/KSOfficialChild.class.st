"
I supply the opaque opaque_external_type_02_child layout from the upstream test checkout.

	KSStruct named: 'opaque_external_type_02_child'
"
Class {
	#name : 'KSOfficialChild',
	#superclass : 'KSInterpretedStruct',
	#category : 'Kaitai-Tests-Official-Support',
	#package : 'Kaitai-Tests-Official',
	#tag : 'Support'
}

{ #category : 'description' }
KSOfficialChild class >> ksyId [

	^ 'opaque_external_type_02_child'
]

{ #category : 'initialization' }
KSOfficialChild >> initialize [

	super initialize.
	self setType: (KSDescription fromFile: (KSReferences format: self class ksyId)) type
]
