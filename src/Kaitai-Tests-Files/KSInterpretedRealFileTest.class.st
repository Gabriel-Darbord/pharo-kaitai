"
I interpret the descriptions of the real files. I compare the values and their places.
"
Class {
	#name : 'KSInterpretedRealFileTest',
	#superclass : 'KSRealFileTest',
	#category : 'Kaitai-Tests-Files',
	#package : 'Kaitai-Tests-Files'
}

{ #category : 'testing' }
KSInterpretedRealFileTest class >> shouldInheritSelectors [

	^ true
]

{ #category : 'running' }
KSInterpretedRealFileTest >> differencesOf: aRealFile [

	^ aRealFile differencesWhenInterpreted
]
