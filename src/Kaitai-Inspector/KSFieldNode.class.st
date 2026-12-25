"
I am one line in the tree of fields: a structure, a field of one, or an element of a repeated field.

```smalltalk
| root |
root := KSFieldNode for: (description readBytes: bytes).
root children.    ""a node for each field""
(root nodeAt: 16 in: root data) path    ""the field that byte 16 belongs to, such as 'header.width'""
```

A computed field is read when its line is shown. When that fails, the line shows the error.
"
Class {
	#name : 'KSFieldNode',
	#superclass : 'Object',
	#instVars : [
		'name',
		'parent',
		'span',
		'isRead',
		'value',
		'problem',
		'children'
	],
	#category : 'Kaitai-Inspector',
	#package : 'Kaitai-Inspector'
}

{ #category : 'instance creation' }
KSFieldNode class >> for: aStruct [
	"Answer the root of the tree for a structure."

	^ self new
		  setName: aStruct ksTypeName
		  parent: nil
		  value: aStruct
		  span: nil
]

{ #category : 'printing' }
KSFieldNode >> bytesText [

	^ String streamContents: [ :out |
			  (value first: (value size min: 16)) do: [ :each |
					  each
						  printOn: out
						  base: 16
						  length: 2
						  padded: true.
					  out space ].
			  value size > 16 ifTrue: [ out << '... ' ].
			  out << '(' << (self count: value size of: 'byte') << ')' ]
]

{ #category : 'accessing' }
KSFieldNode >> children [

	^ children ifNil: [
			  children := self isStruct
				              ifTrue: [ self fieldNodes ]
				              ifFalse: [
						              value isArray
							              ifTrue: [ self elementNodes ]
							              ifFalse: [ #(  ) ] ] ]
]

{ #category : 'printing' }
KSFieldNode >> count: anInteger of: aString [

	^ '{1} {2}{3}' format: {
			  anInteger.
			  aString.
			  (anInteger = 1
				   ifTrue: [ '' ]
				   ifFalse: [ 's' ]) }
]

{ #category : 'testing' }
KSFieldNode >> covers: anOffset in: aByteArray [

	^ span data == aByteArray and: [ span isEmpty not and: [ anOffset between: span firstByte and: span lastByte ] ]
]

{ #category : 'accessing' }
KSFieldNode >> data [
	"Answer the bytes that belong to me, or nil when they are not known: those of the whole read, or what a `process` made."

	^ self span ifNil: [ parent ifNil: [ value ksStream bytes ] ifNotNil: [ parent data ] ] ifNotNil: [ span data ]
]

{ #category : 'private' }
KSFieldNode >> elementNodes [

	| spans |
	spans := span ifNil: [ #(  ) ] ifNotNil: [ span elements ].
	^ Array new: value size streamContents: [ :out |
			  value withIndexDo: [ :each :index |
					  out nextPut: (self class new
							   setName: ('[{1}]' format: { (index - 1) })
							   parent: self
							   value: each
							   span: (spans at: index ifAbsent: [ nil ])) ] ]
]

{ #category : 'private' }
KSFieldNode >> fieldNodes [

	^ value ksFieldNames collect: [ :each | self class new setName: each parent: self ] as: Array
]

{ #category : 'testing' }
KSFieldNode >> hasStructs [

	^ self isStruct or: [ value isArray and: [ value anySatisfy: [ :each | each isKindOf: KSStruct ] ] ]
]

{ #category : 'accessing' }
KSFieldNode >> indexes [
	"Answer where I stand in the tree: the index in every list of children from the root down to me."

	^ parent ifNil: [ #(  ) ] ifNotNil: [ parent indexes copyWith: (parent children identityIndexOf: self) ]
]

{ #category : 'testing' }
KSFieldNode >> isLeaf [

	^ (self isStruct or: [ value isArray ]) not
]

{ #category : 'testing' }
KSFieldNode >> isPlaced [

	^ (isRead or: [ parent value ksHasRead: name ]) and: [ self span isNotNil ]
]

{ #category : 'testing' }
KSFieldNode >> isStruct [

	^ self value isKindOf: KSStruct
]

{ #category : 'accessing' }
KSFieldNode >> keepsPlaces [
	"Answer whether the fields of my structure know their place."

	^ self isStruct and: [ value ksFieldNames anySatisfy: [ :each | (value ksSpanOf: each) isNotNil ] ]
]

{ #category : 'accessing' }
KSFieldNode >> name [

	^ name
]

{ #category : 'searching' }
KSFieldNode >> nodeAt: anOffset in: aByteArray [
	"Answer the deepest node that a byte belongs to, or nil. Only what was read already is looked at."

	| node |
	node := self nodeInsideAt: anOffset in: aByteArray.
	(node isNotNil and: [ node isLeaf ]) ifTrue: [ ^ node ].
	self
		nodesAt: anOffset
		in: aByteArray
		do: [ :each | (node isNil or: [ each span sizeInBits < node span sizeInBits ]) ifTrue: [ node := each ] ].
	^ node
]

{ #category : 'searching' }
KSFieldNode >> nodeInsideAt: anOffset in: aByteArray [
	"Go down through the nodes that have the byte. This finds most bytes, and is quick in a large file."

	| found |
	found := nil.
	self placedChildren do: [ :each |
			((each covers: anOffset in: aByteArray) and: [ found isNil or: [ each span sizeInBits < found span sizeInBits ] ]) ifTrue: [
				found := each ] ].
	^ found ifNotNil: [ (found nodeInsideAt: anOffset in: aByteArray) ifNil: [ found ] ]
]

{ #category : 'searching' }
KSFieldNode >> nodesAt: anOffset in: aByteArray do: aBlock [
	"A computed field may lie outside of its structure, so all structures are looked at."

	self placedChildren do: [ :each |
			(each covers: anOffset in: aByteArray) ifTrue: [ aBlock value: each ].
			each hasStructs ifTrue: [ each nodesAt: anOffset in: aByteArray do: aBlock ] ]
]

{ #category : 'accessing' }
KSFieldNode >> parent [

	^ parent
]

{ #category : 'accessing' }
KSFieldNode >> path [
	"Answer my path as KSStruct>>#valueAt: takes it. That of the root is empty."

	| before |
	parent ifNil: [ ^ '' ].
	before := parent path.
	(before isEmpty or: [ name beginsWith: '[' ]) ifTrue: [ ^ before , name ].
	^ '{1}.{2}' format: {
			  before.
			  name }
]

{ #category : 'printing' }
KSFieldNode >> placeText [
	"Answer where I start and how long I am."

	self span ifNil: [ ^ '' ].
	^ '0x{1}, {2}{3}' format: {
			  (span firstByte printStringBase: 16).
			  (span sizeInBits \\ 8 = 0
				   ifTrue: [ self count: span sizeInBits // 8 of: 'byte' ]
				   ifFalse: [ self count: span sizeInBits of: 'bit' ]).
			  (span isUnpacked
				   ifTrue: [ ', unpacked' ]
				   ifFalse: [ '' ]) }
]

{ #category : 'private' }
KSFieldNode >> placedChildren [
	"Answer the children with a place, without reading a computed field that nobody asked for."

	^ self children select: [ :each | each isPlaced ]
]

{ #category : 'printing' }
KSFieldNode >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << name << ')'
]

{ #category : 'accessing' }
KSFieldNode >> problem [
	"Answer the error that reading me ended in, or nil."

	self read.
	^ problem
]

{ #category : 'private' }
KSFieldNode >> read [

	| struct |
	isRead ifTrue: [ ^ self ].
	isRead := true.
	struct := parent value.
	[ value := struct at: name ]
		on: KSError
		do: [ :error | problem := error ].
	span := struct ksSpanOf: name
]

{ #category : 'initialization' }
KSFieldNode >> setName: aString parent: aNode [

	name := aString.
	parent := aNode.
	isRead := false
]

{ #category : 'initialization' }
KSFieldNode >> setName: aString parent: aNode value: anObject span: aSpan [

	name := aString.
	parent := aNode.
	value := anObject.
	span := aSpan.
	isRead := true
]

{ #category : 'accessing' }
KSFieldNode >> span [
	"Answer my KSSpan, or nil when I have no place in the data."

	self read.
	^ span
]

{ #category : 'accessing' }
KSFieldNode >> value [
	"Answer my value. That of a computed field is read now, when nobody asked for it before."

	self read.
	^ value
]

{ #category : 'printing' }
KSFieldNode >> valueText [
	"Answer my value in a few words."

	self read.
	problem ifNotNil: [ ^ problem problem ].
	self isStruct ifTrue: [ ^ value ksTitle ifNil: [ value ksTypeName ] ].
	value isArray ifTrue: [ ^ self count: value size of: 'element' ].
	value isString ifTrue: [ ^ (value truncateTo: 200) printString ].
	(value isKindOf: ByteArray) ifTrue: [ ^ self bytesText ].
	(value isKindOf: KSEnumValue) ifTrue: [
			^ '{1} ({2})' format: {
					  value name.
					  value value } ].
	^ value ifNil: [ '' ] ifNotNil: [ value printString ]
]
