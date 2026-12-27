"
I am a structure read by an interpreted description. My KSTypeSpec says what my fields are.

- ksValues has the value of each field at its index. An instance that was not asked for has nil there.
- ksItem is `_`: the value a repetition or a rule looks at.
- ksBounds has two numbers for each field: the bits where it starts and ends in its stream. ksDetails has, for some fields, what else tells their place: the ends of the elements, and the stream when it is not mine.
"
Class {
	#name : 'KSInterpretedStruct',
	#superclass : 'KSStruct',
	#instVars : [
		'ksType',
		'ksValues',
		'ksItem',
		'ksBounds',
		'ksDetails'
	],
	#category : 'Kaitai-Core-Reading',
	#package : 'Kaitai-Core',
	#tag : 'Reading'
}

{ #category : 'fields' }
KSInterpretedStruct >> at: aName ifAbsent: aBlock [

	^ self ksValueOf: ((ksType fieldNamed: aName) ifNil: [ ^ aBlock value ])
]

{ #category : 'fields' }
KSInterpretedStruct >> includesField: aName [

	^ (ksType fieldNamed: aName) isNotNil
]

{ #category : 'reading' }
KSInterpretedStruct >> ksArguments: anArray [

	ksType parameters with: anArray do: [ :each :value | ksValues at: each index put: value ]
]

{ #category : 'writing' }
KSInterpretedStruct >> ksChooseEndian [

	ksType endianSwitch ifNotNil: [ :switch | ksLittleEndian := switch isLittleIn: self ]
]

{ #category : 'places' }
KSInterpretedStruct >> ksEndOf: aField on: aStream [

	(ksDetails isNotNil and: [ (ksDetails at: aField index) isNotNil ]) ifTrue: [
		^ (ksDetails at: aField index) stop: aStream bitOffset ].
	ksBounds at: aField index * 2 put: aStream bitOffset
]

{ #category : 'places' }
KSInterpretedStruct >> ksEndOfElementOf: aField on: aStream [

	(ksDetails at: aField index) addStop: aStream bitOffset
]

{ #category : 'writing' }
KSInterpretedStruct >> ksEnumeration: enum [

	^ enum enum
]

{ #category : 'writing' }
KSInterpretedStruct >> ksEvaluate: expression item: item [

	| saved |
	saved := ksItem.
	ksItem := item.
	^ [ expression evaluateIn: self ] ensure: [ ksItem := saved ]
]

{ #category : 'fields' }
KSInterpretedStruct >> ksFieldNames [

	^ ksType fieldNames
]

{ #category : 'testing' }
KSInterpretedStruct >> ksHasRead: aName [
	"Answer whether the value of a field is there already. That of an instance may still have to be read."

	^ (ksValues at: (ksType fieldNamed: aName) index) isNotNil
]

{ #category : 'writing' }
KSInterpretedStruct >> ksIdentity [

	^ ksType
]

{ #category : 'reading' }
KSInterpretedStruct >> ksIndex: anInteger [

	ksIndex := anInteger
]

{ #category : 'reading' }
KSInterpretedStruct >> ksInstance: aName do: aBlock [

	| item |
	item := ksItem.
	^ [ super ksInstance: aName do: aBlock ] ensure: [ ksItem := item ]
]

{ #category : 'fields' }
KSInterpretedStruct >> ksInstanceNames [

	^ ksType instances collect: [ :each | each name ]
]

{ #category : 'reading' }
KSInterpretedStruct >> ksItem [
	"Answer `_`: the value a repetition or a rule looks at."

	^ ksItem
]

{ #category : 'reading' }
KSInterpretedStruct >> ksItem: anObject [

	ksItem := anObject
]

{ #category : 'reading' }
KSInterpretedStruct >> ksKeep: aStruct [

	| field |
	field := ksType fieldNamed: aStruct ksOwnerField.
	(field isNil or: [ field isInstance ]) ifTrue: [ ^ self ].
	aStruct ksOwnerIndex ifNil: [ ^ self ksStore: aStruct for: field ].
	(ksValues at: field index) size = aStruct ksOwnerIndex ifTrue: [ (ksValues at: field index) add: aStruct ]
]

{ #category : 'writing' }
KSInterpretedStruct >> ksLayout [

	^ KSWriteLayout new fieldsOf: ksType
]

{ #category : 'reading' }
KSInterpretedStruct >> ksReadFields [

	ksStream session recordsPositions ifTrue: [ ksBounds := Array new: ksType numberOfFields * 2 ].
	ksType endianSwitch ifNotNil: [ :switch | ksLittleEndian := switch isLittleIn: self ].
	ksType seq do: [ :each |
			ksField := each name.
			each readIn: self from: ksStream ]
]

{ #category : 'places' }
KSInterpretedStruct >> ksRecordsPositions [

	^ ksBounds isNotNil
]

{ #category : 'writing' }
KSInterpretedStruct >> ksSet: name to: value [

	ksValues at: (ksType fieldNamed: name) index put: value
]

{ #category : 'accessing' }
KSInterpretedStruct >> ksSpanOf: aName [
	"Answer the KSSpan of a field, or nil when it was not read from the data."

	| index start |
	index := (ksType fieldNamed: aName) index.
	ksBounds ifNil: [ ^ nil ].
	(ksDetails isNotNil and: [ (ksDetails at: index) isNotNil ]) ifTrue: [ ^ ksDetails at: index ].
	start := ksBounds at: index * 2 - 1.
	start ifNil: [ ^ nil ].
	^ (KSSpan on: ksStream from: start)
		  stop: (ksBounds at: index * 2);
		  yourself
]

{ #category : 'places' }
KSInterpretedStruct >> ksStartOf: aField on: aStream [

	(aField repetition isNil and: [ aStream == ksStream ]) ifTrue: [ ^ ksBounds at: aField index * 2 - 1 put: aStream bitOffset ].
	ksDetails ifNil: [ ksDetails := Array new: ksType numberOfFields ].
	ksDetails at: aField index put: (KSSpan on: aStream from: aStream bitOffset)
]

{ #category : 'reading' }
KSInterpretedStruct >> ksStore: aValue for: aField [

	ksValues at: aField index put: aValue
]

{ #category : 'reading' }
KSInterpretedStruct >> ksStructInside: aField [
	"The field has no value yet. When it is a structure and something inside of it asks, answer the part that is there."

	| struct |
	ksField = aField name ifFalse: [ ^ nil ].
	struct := ksStream session current.
	[ struct isNil or: [ struct ksOwner == self ] ] whileFalse: [ struct := struct ksOwner ].
	^ struct ifNotNil: [ (struct ksOwnerField = aField name and: [ struct ksOwnerIndex isNil ]) ifTrue: [ struct ] ]
]

{ #category : 'printing' }
KSInterpretedStruct >> ksTitle [

	^ ksType titleExpression ifNotNil: [ :title | self ksTitleFrom: [ title evaluateIn: self ] ]
]

{ #category : 'structure' }
KSInterpretedStruct >> ksType [
	"Answer my KSTypeSpec."

	^ ksType
]

{ #category : 'structure' }
KSInterpretedStruct >> ksTypeName [

	^ ksType name
]

{ #category : 'writing' }
KSInterpretedStruct >> ksValidate: rules item: item [

	| saved |
	saved := ksItem.
	ksItem := item.
	[ rules do: [ :rule | rule check: item in: self ] ] ensure: [ ksItem := saved ]
]

{ #category : 'reading' }
KSInterpretedStruct >> ksValueOf: aField [
	"Answer the value of a field. An instance is read or computed when it is first asked for."

	| value |
	ksType == aField owner ifFalse: [ ^ super ksValueOf: ((ksType fieldNamed: aField name) ifNil: [ aField ]) ].
	value := ksValues at: aField index.
	value ifNotNil: [ ^ value ].
	aField isInstance ifFalse: [ ^ ksField ifNotNil: [ self ksStructInside: aField ] ].
	self ksInstance: aField name do: [ [ aField computeIn: self ] ifCurtailed: [ ksValues at: aField index put: nil ] ].
	^ ksValues at: aField index
]

{ #category : 'initialization' }
KSInterpretedStruct >> setType: aTypeSpec [

	ksType := aTypeSpec.
	ksValues := Array new: aTypeSpec numberOfFields
]
