"
I describe what each field needs before a write. Limitations name paths through a switch too. The selected case is checked again for a particular object.

	description writeContract limitations
"
Class {
	#name : 'KSWriteContract',
	#superclass : 'Object',
	#instVars : [
		'fields',
		'limitations'
	],
	#category : 'Kaitai-Runtime-Writing',
	#package : 'Kaitai-Runtime',
	#tag : 'Writing'
}

{ #category : 'building' }
KSWriteContract class >> map: pairs [

	| map |
	map := Dictionary new.
	pairs pairsDo: [ :key :value | map at: key put: value ].
	^ map
]

{ #category : 'accessing' }
KSWriteContract >> addFields: layouts [

	layouts do: [ :field |
			| location |
			location := field at: #location.
			fields at: location put: (self requirementFor: field).
			field at: #reader ifPresent: [ :reader | self inspectReader: reader at: location ] ]
]

{ #category : 'accessing' }
KSWriteContract >> fields [

	^ fields
]

{ #category : 'initialization' }
KSWriteContract >> initialize [

	super initialize.
	fields := OrderedDictionary new.
	limitations := OrderedDictionary new
]

{ #category : 'accessing' }
KSWriteContract >> inspectBranches: reader at: location [

	reader at: #base ifPresent: [ :base | self inspectReader: base at: location ].
	reader at: #cases ifPresent: [ :cases |
			cases withIndexDo: [ :each :index |
					self inspectReader: each last at: (String streamContents: [ :out |
								 (out << location)
									 << '/case/';
									 print: index - 1 ]) ].
			(reader at: #default) ifNotNil: [ :default | self inspectReader: default at: location , '/default' ] ]
]

{ #category : 'accessing' }
KSWriteContract >> inspectReader: reader at: location [

	reader
		at: #encoding
		ifPresent: [ :encoding |
		(KSEncoding includes: encoding) ifFalse: [ limitations at: location put: 'unsupported encoding ' , encoding ] ].
	reader at: #type ifPresent: [ :type | type ifNil: [ limitations at: location put: 'opaque type has no layout' ] ].
	reader
		at: #process
		ifPresent: [ :name | (KSProcess hasInverse: name) ifFalse: [ limitations at: location put: 'no inverse for ' , name ] ].
	self inspectBranches: reader at: location
]

{ #category : 'accessing' }
KSWriteContract >> limitations [

	^ limitations
]

{ #category : 'accessing' }
KSWriteContract >> requirementFor: field [

	| kind |
	kind := field at: #kind.
	kind = #computed ifTrue: [ ^ 'computed, read only' ].
	kind = #parameter ifTrue: [ ^ 'parameter, supply at construction' ].
	^ String streamContents: [ :out |
			  out << (field at: #name).
			  out << ((field includesKey: #contents)
				   ifTrue: [ ' (fixed contents)' ]
				   ifFalse: [
						   (field includesKey: #repeat)
							   ifTrue: [ ' (supply a collection)' ]
							   ifFalse: [ ' (supply a value)' ] ]).
			  (field at: #condition) ifNotNil: [ out << ' when present' ].
			  kind = #instance ifTrue: [ out << ' or disable this instance' ] ]
]
