Extension { #name : 'KSStruct' }

{ #category : '*Kaitai-Inspector' }
KSStruct >> inspectionFields: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Fields'>
	^ aBuilder instantiate: KSStructPresenter on: self
]
