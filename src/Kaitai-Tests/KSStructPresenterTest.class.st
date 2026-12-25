"
I am the test of the class whose name I start with.
"
Class {
	#name : 'KSStructPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter'
	],
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'running' }
KSStructPresenterTest >> clickOnByte: anOffset [
	"Send what the text gets from a click: the hand sends click: between the two events of the button."

	| area point event |
	area := presenter bytes adapter widget textArea.
	point := area bounds origin + (area paragraph characterBlockForIndex: (presenter page indexOf: anOffset)) topLeft + (2 @ 5).
	event := [ :type :buttons |
		         MouseButtonEvent new
			         setType: type
			         position: point
			         which: 4
			         buttons: buttons
			         hand: area activeHand
			         stamp: Time millisecondClockValue ].
	area handleEvent: (event value: #mouseDown value: 4).
	area click: (event value: #mouseUp value: 0).
	area handleEvent: (event value: #mouseUp value: 0)
]

{ #category : 'running' }
KSStructPresenterTest >> openOn: aByteArray [

	presenter := KSStructPresenter on: ((KSDescription fromString: 'meta: {id: sample, endian: be}
seq:
  - {id: head, type: u1}
  - {id: items, type: item, repeat: expr, repeat-expr: 2}
  - {id: rest, size-eos: true}
types:
  item:
    seq:
      - {id: a, type: u1}
      - {id: b, type: u1}
') readBytes: aByteArray).
	presenter open
]

{ #category : 'running' }
KSStructPresenterTest >> tearDown [

	presenter ifNotNil: [ presenter window close ].
	super tearDown
]

{ #category : 'tests' }
KSStructPresenterTest >> testByteInTheMiddleOfALongFieldKeepsThePage [

	self openOn: #[ 1 2 3 4 5 ] , (ByteArray new: 10000).
	presenter showPage: presenter page next.
	presenter showFieldAt: (presenter page indexOf: 5000).
	self assert: presenter tree selectedItem path equals: 'rest'.
	self assert: presenter page start equals: 4096
]

{ #category : 'tests' }
KSStructPresenterTest >> testByteSelectsItsField [

	self openOn: #[ 1 2 3 4 5 6 7 ].
	presenter showFieldAt: (presenter page indexOf: 4).
	self assert: presenter tree selectedItem path equals: 'items[1].b'.
	presenter showFieldAt: (presenter page indexOf: 0).
	self assert: presenter tree selectedItem path equals: 'head'
]

{ #category : 'tests' }
KSStructPresenterTest >> testClick [

	self openOn: #[ 1 2 3 4 5 6 7 ].
	self clickOnByte: 3.
	self assert: presenter tree selectedItem path equals: 'items[1].a'
]

{ #category : 'tests' }
KSStructPresenterTest >> testFieldShowsItsBytes [
	"Selecting a field that lies on another page goes there."

	self openOn: #[ 1 2 3 4 5 ] , (ByteArray new: 10000).
	self assert: presenter page isFirst.
	presenter showPage: presenter page next.
	self assert: presenter page start equals: 4096.
	presenter tree selectPath: #( 1 ).
	self assert: presenter page start equals: 0.
	self assert: presenter bytes text equals: presenter page text.
	self assert: presenter bytes selectionInterval equals: (11 to: 12)
]

{ #category : 'tests' }
KSStructPresenterTest >> testInspectorShowsTheFields [

	self assert: (KSStruct >> #inspectionFields: hasPragmaNamed: #inspectorPresentationOrder:title:).
	self openOn: #[ 1 2 3 4 5 ].
	self assert: (presenter tree roots collect: [ :each | each name ] as: Array) equals: #( 'head' 'items' 'rest' )
]

{ #category : 'tests' }
KSStructPresenterTest >> testStructureWithInstancesOnly [

	presenter := KSStructPresenter on: ((KSDescription fromString: 'meta: {id: sample}
instances:
  far: {pos: 1, type: u1}
') readBytes: #[ 1 2 ]).
	presenter open.
	self assert: presenter bytes text equals: presenter page text.
	presenter tree selectPath: #( 1 ).
	self assert: (presenter page offsetAt: presenter bytes selectionInterval first) equals: 1
]
