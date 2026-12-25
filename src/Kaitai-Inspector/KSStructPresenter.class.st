"
I show a structure as a tree of its fields, beside the bytes it was read from. A field that is selected shows its bytes, and a byte that is clicked shows its field.

```smalltalk
(KSStructPresenter on: (description readFile: 'logo.png')) open
```

The inspector shows me for every structure. Only the interpreter keeps the place of the fields, so for a structure of a generated class there is the tree alone.
"
Class {
	#name : 'KSStructPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'root',
		'tree',
		'bytes',
		'page',
		'place',
		'previousButton',
		'nextButton',
		'isFollowing'
	],
	#category : 'Kaitai-Inspector',
	#package : 'Kaitai-Inspector'
}

{ #category : 'accessing' }
KSStructPresenter >> bytes [

	^ bytes
]

{ #category : 'layout' }
KSStructPresenter >> defaultLayout [

	root keepsPlaces ifFalse: [
			^ SpBoxLayout newVertical
				  add: tree;
				  yourself ].
	^ SpPanedLayout newLeftToRight
		  positionOfSlider: 0.5;
		  add: tree;
		  add: (SpBoxLayout newVertical
				   add: bytes;
				   add: (SpBoxLayout newHorizontal
						    add: place;
						    add: previousButton expand: false;
						    add: nextButton expand: false;
						    yourself)
				   expand: false;
				   yourself);
		  yourself
]

{ #category : 'initialization' }
KSStructPresenter >> initializePresenters [

	self initializeTree.
	bytes := self newText.
	bytes
		beNotEditable;
		beNotWrapWord;
		addStyle: 'code'.
	bytes eventHandler whenMouseUpDo: [ :event | self showFieldAtCursor ].
	place := self newLabel.
	previousButton := self newButton.
	previousButton
		iconName: #smallBack;
		help: 'Show the bytes before these';
		action: [ self showPage: page previous ].
	nextButton := self newButton.
	nextButton
		iconName: #smallForward;
		help: 'Show the bytes after these';
		action: [ self showPage: page next ].
	root keepsPlaces ifTrue: [ self showPage: (KSHexPage on: root data at: 0) ]
]

{ #category : 'initialization' }
KSStructPresenter >> initializeTree [

	tree := self newTreeTable.
	tree
		addColumn: ((SpStringTableColumn title: 'Field' evaluated: [ :each | each name ])
				 width: 180;
				 yourself);
		addColumn: (SpStringTableColumn title: 'Value' evaluated: [ :each | each valueText ]).
	root keepsPlaces ifTrue: [
			tree addColumn: ((SpStringTableColumn title: 'Place' evaluated: [ :each | each placeText ])
					 width: 130;
					 yourself) ].
	tree
		children: [ :each | each children ];
		beResizable;
		roots: root children;
		whenSelectionChangedDo: [ :selection | selection selectedItem ifNotNil: [ :node | self showBytesOf: node ] ];
		whenActivatedDo: [ :selection | selection selectedItem ifNotNil: [ :node | node value inspect ] ]
]

{ #category : 'initialization' }
KSStructPresenter >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: root value ksTypeName;
		initialExtent: 1100 @ 600
]

{ #category : 'testing' }
KSStructPresenter >> isShowing: aSpan [
	"A long field whose first page is not shown may still have been found by a click on one of its bytes."

	^ (page includes: aSpan firstByte) or: [ isFollowing and: [ aSpan lastByte >= page start ] ]
]

{ #category : 'updating' }
KSStructPresenter >> mark: aSpan [

	| intervals |
	bytes removeAllTextSegmentDecorations.
	intervals := page intervalsFrom: aSpan firstByte to: aSpan lastByte.
	intervals do: [ :each |
			bytes addTextSegmentDecoration: (SpTextPresenterDecorator forHighlight
					 interval: (each first to: each last + 1);
					 yourself) ].
	(isFollowing or: [ intervals isEmpty ]) ifFalse: [ self scrollTo: intervals first ]
]

{ #category : 'accessing' }
KSStructPresenter >> page [

	^ page
]

{ #category : 'updating' }
KSStructPresenter >> scrollTo: anInterval [
	"Selecting a part of the text scrolls there."

	bytes selectionInterval: anInterval
]

{ #category : 'initialization' }
KSStructPresenter >> setModelBeforeInitialization: aStruct [

	root := KSFieldNode for: aStruct.
	isFollowing := false
]

{ #category : 'updating' }
KSStructPresenter >> showBytesOf: aNode [
	"Mark the bytes of a field, and go to the page they start on."

	root keepsPlaces ifFalse: [ ^ self ].
	place label: (String streamContents: [ :out |
				 out << aNode path.
				 aNode placeText ifNotEmpty: [ :text | out << ': ' << text ] ]).
	aNode span ifNil: [ ^ bytes removeAllTextSegmentDecorations ].
	(page bytes == aNode data and: [ self isShowing: aNode span ]) ifFalse: [
		self showPage: (KSHexPage on: aNode data at: (aNode span firstByte min: aNode data size - 1 max: 0)) ].
	self mark: aNode span
]

{ #category : 'updating' }
KSStructPresenter >> showFieldAt: anIndex [
	"Select the field that has the byte at a character of the text."

	| node |
	node := (page offsetAt: anIndex) ifNotNil: [ :offset | root nodeAt: offset in: page bytes ].
	node ifNil: [ ^ self ].
	isFollowing := true.
	[
		| path |
		path := node indexes.
		1 to: path size - 1 do: [ :size | tree expandPath: (path first: size) ].
		tree selectPath: path scrollToSelection: true.
		self showBytesOf: node ] ensure: [ isFollowing := false ]
]

{ #category : 'updating' }
KSStructPresenter >> showFieldAtCursor [

	isFollowing ifTrue: [ ^ self ].
	bytes cursorPositionIndex ifNotNil: [ :index | self showFieldAt: index ]
]

{ #category : 'updating' }
KSStructPresenter >> showPage: aPage [

	page := aPage.
	bytes text: page text.
	self scrollTo: (1 to: 0).
	bytes removeAllTextSegmentDecorations.
	previousButton enabled: page isFirst not.
	nextButton enabled: page isLast not
]

{ #category : 'accessing' }
KSStructPresenter >> tree [

	^ tree
]
