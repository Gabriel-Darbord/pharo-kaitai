"
I generate classes from the descriptions of the real files, and compare the values that they read. Generated classes do not keep the places of their fields.
"
Class {
	#name : 'KSGeneratedRealFileTest',
	#superclass : 'KSRealFileTest',
	#category : 'Kaitai-Tests-Files',
	#package : 'Kaitai-Tests-Files'
}

{ #category : 'testing' }
KSGeneratedRealFileTest class >> shouldInheritSelectors [

	^ true
]

{ #category : 'running' }
KSGeneratedRealFileTest >> differencesOf: aRealFile [

	^ aRealFile differencesWhenGenerated
]
