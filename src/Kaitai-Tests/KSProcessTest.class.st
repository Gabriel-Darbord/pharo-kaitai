"
I am the test of the class whose name I start with.
"
Class {
	#name : 'KSProcessTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'tests' }
KSProcessTest >> testDamagedZlib [

	self should: [ KSProcess zlib: #[ 1 2 3 4 5 6 7 8 ] session: KSReadSession new ] raise: KSProcessError
]

{ #category : 'tests' }
KSProcessTest >> testRotate [

	self assert: (KSProcess rol: #[ 2r10000001 ] by: 1) equals: #[ 2r00000011 ].
	self assert: (KSProcess ror: #[ 2r10000001 ] by: 1) equals: #[ 2r11000000 ]
]

{ #category : 'tests' }
KSProcessTest >> testUnknownRoutine [

	self should: [ KSProcess process: #[ 1 ] with: 'nobody_wrote_this' arguments: #(  ) ] raise: KSProcessError
]

{ #category : 'tests' }
KSProcessTest >> testXor [

	self assert: (KSProcess xor: #[ 1 2 3 ] with: 255) equals: #[ 254 253 252 ].
	self assert: (KSProcess xor: #[ 1 2 3 ] with: #[ 1 2 ]) equals: #[ 0 0 2 ].
	self should: [ KSProcess xor: #[ 1 ] with: #[  ] ] raise: KSProcessError.
	self should: [ KSProcess xor: #[ 1 ] with: 256 ] raise: KSProcessError
]
