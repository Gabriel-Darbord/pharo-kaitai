"
I am the test of the class whose name I start with.
"
Class {
	#name : 'KSFieldNodeTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'running' }
KSFieldNodeTest >> node: aName of: aNode [

	^ aNode children detect: [ :each | each name = aName ]
]

{ #category : 'running' }
KSFieldNodeTest >> root [
	"Answer the tree of a structure with a list, an unpacked part, bits, and computed fields."

	^ KSFieldNode for: ((KSDescription fromString: 'meta: {id: sample, endian: be}
seq:
  - {id: count, type: u1}
  - {id: items, type: item, repeat: expr, repeat-expr: count}
  - {id: high, type: b4}
  - {id: low, type: b4}
  - {id: packed, size: 2, process: xor(1), type: item}
  - {id: rest, size-eos: true}
instances:
  first_a: {value: ''items[0].a''}
  last: {pos: 0, type: u1}
  broken: {pos: 100, type: u1}
types:
  item:
    seq:
      - {id: a, type: u1}
      - {id: b, type: u1}
') readBytes: #[ 2 10 11 12 13 16rAB 3 4 0 0 0 ])
]

{ #category : 'tests' }
KSFieldNodeTest >> testChildren [

	| root items |
	root := self root.
	self
		assert: (root children collect: [ :each | each name ])
		equals: #( 'count' 'items' 'high' 'low' 'packed' 'rest' 'first_a' 'last' 'broken' ).
	items := self node: 'items' of: root.
	self assert: items valueText equals: '2 elements'.
	self assert: items placeText equals: '0x1, 4 bytes'.
	self assert: (self node: 'b' of: items children second) path equals: 'items[1].b'.
	self assert: (self node: 'b' of: items children second) value equals: 13.
	self assert: (self node: 'b' of: items children second) indexes equals: #( 2 2 2 )
]

{ #category : 'tests' }
KSFieldNodeTest >> testComputedFieldsAreReadWhenShown [

	| root last |
	root := self root.
	self assert: (root nodeAt: 0 in: root data) name equals: 'count'.
	last := self node: 'last' of: root.
	self deny: last isPlaced.
	self assert: last valueText equals: '2'.
	self assert: last isPlaced
]

{ #category : 'tests' }
KSFieldNodeTest >> testErrorIsShown [

	| broken |
	broken := self node: 'broken' of: self root.
	self assert: broken problem class equals: KSEndOfStreamError.
	self assert: broken valueText equals: broken problem problem.
	self assertEmpty: broken children
]

{ #category : 'tests' }
KSFieldNodeTest >> testNodeOfAByte [

	| root |
	root := self root.
	#( 0 'count' 1 'items[0].a' 4 'items[1].b' 8 'rest' 10 'rest' ) pairsDo: [ :offset :path |
		self assert: (root nodeAt: offset in: root data) path equals: path ].
	self assert: (root nodeAt: 11 in: root data) isNil
]

{ #category : 'tests' }
KSFieldNodeTest >> testNodeOfAnUnpackedByte [
	"The bytes that a process made have offsets of their own."

	| root a |
	root := self root.
	a := self node: 'a' of: (self node: 'packed' of: root).
	self assert: a value equals: 2.
	self assert: a placeText equals: '0x0, 1 byte, unpacked'.
	self assert: a data equals: #[ 2 5 ].
	self assert: (root nodeAt: 1 in: a data) path equals: 'packed.b'
]

{ #category : 'tests' }
KSFieldNodeTest >> testStructureWithInstancesOnly [
	"No field has a place before it is asked for, as in the description of ext2."

	| root |
	root := KSFieldNode for: ((KSDescription fromString: 'meta: {id: a}
instances:
  x: {pos: 1, type: u1}') readBytes: #[ 1 2 ]).
	self assert: root keepsPlaces.
	self assert: root data equals: #[ 1 2 ].
	self assert: root children first placeText equals: '0x1, 1 byte'
]

{ #category : 'tests' }
KSFieldNodeTest >> testStructureWithoutPlaces [
	"The structures of generated classes do not know where their fields are."

	| struct root |
	struct := self root value.
	root := KSFieldNode for: ((KSDescription fromString: 'meta: {id: a}
seq:
  - {id: x, type: u1}') readStream: (KSStream on: #[ 1 ] session: (KSReadSession new
					           recordsPositions: false;
					           yourself))).
	self assert: (KSFieldNode for: struct) keepsPlaces.
	self deny: root keepsPlaces.
	self assert: root children first placeText equals: ''
]
