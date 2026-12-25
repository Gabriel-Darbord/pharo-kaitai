"
I make the reader wrong for a moment, to see whether the checks find it.

While I am planted, I stand in the method dictionary in the place of a method, and the virtual machine sends me #run:with:in: for each call. My action then gets the receiver, the arguments and the original method.

```smalltalk
KSPlantedFault wrongBitOrder during: [ KSRealFile all first differencesWhenInterpreted ]
```
"
Class {
	#name : 'KSPlantedFault',
	#superclass : 'Object',
	#instVars : [
		'class',
		'selector',
		'original',
		'action'
	],
	#category : 'Kaitai-Tests-Files',
	#package : 'Kaitai-Tests-Files'
}

{ #category : 'instance creation' }
KSPlantedFault class >> in: aClass at: aSelector do: aBlock [
	"aBlock gets the receiver, the arguments and the original method of each call, and answers its result."

	^ self new setClass: aClass selector: aSelector action: aBlock
]

{ #category : 'instance creation' }
KSPlantedFault class >> terminatorThatStays [
	"The next field starts at the terminator of a text, and not after it."

	^ self in: KSStream at: #findTerminator:include:consume:eosError: do: [ :receiver :arguments :method |
			  method valueWithReceiver: receiver arguments: {
					  arguments first.
					  arguments second.
					  false.
					  arguments fourth } ]
]

{ #category : 'instance creation' }
KSPlantedFault class >> wrongBitOrder [
	"The first bit is taken from the wrong end of the byte."

	^ self in: KSStream at: #readBitsBe: do: [ :receiver :arguments :method | receiver readBitsLe: arguments first ]
]

{ #category : 'instance creation' }
KSPlantedFault class >> wrongParent [
	"Each structure takes the top-level one for its parent."

	^ self in: KSStruct at: #ksStream:parent:root: do: [ :receiver :arguments :method |
			  method valueWithReceiver: receiver arguments: {
					  arguments first.
					  (arguments second ifNotNil: [ arguments third ]).
					  arguments third } ]
]

{ #category : 'evaluating' }
KSPlantedFault >> during: aBlock [

	original := class >> selector.
	self putInPlace: self.
	^ aBlock ensure: [ self putInPlace: original ]
]

{ #category : 'private' }
KSPlantedFault >> putInPlace: anObject [

	class methodDict at: selector put: anObject.
	selector flushCache
]

{ #category : 'evaluating' }
KSPlantedFault >> run: aSelector with: arguments in: receiver [
	"The virtual machine sends this when it finds an object in a method dictionary that is not a method."

	^ action value: receiver value: arguments value: original
]

{ #category : 'initialization' }
KSPlantedFault >> setClass: aClass selector: aSelector action: aBlock [

	class := aClass.
	selector := aSelector.
	action := aBlock
]
