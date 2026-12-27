Extension { #name : 'KSStruct' }

{ #category : '*Kaitai-Inspector' }
KSStruct >> inspectionFields: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Fields'>
	^ aBuilder instantiate: KSStructPresenter on: self
]

{ #category : '*Kaitai-Inspector' }
KSStruct >> inspectionWrite: aBuilder [

	<inspectorPresentationOrder: 1 title: 'Write preview'>
	^ aBuilder newText
		  beNotEditable;
		  text: (KSWritePreview new textFor: self);
		  yourself
]
