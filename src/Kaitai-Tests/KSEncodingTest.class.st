"
I am the test of the class whose name I start with.
"
Class {
	#name : 'KSEncodingTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'running' }
KSEncodingTest >> codesOf: aByteArray in: aName [

	^ (KSEncoding decode: aByteArray with: aName) asArray collect: [ :each | each asInteger ]
]

{ #category : 'tests' }
KSEncodingTest >> testDamagedText [

	self should: [ KSEncoding decode: #[ 200 ] with: 'ASCII' ] raise: KSEncodingError.
	self should: [ KSEncoding decode: #[ 16rC3 ] with: 'UTF-8' ] raise: KSEncodingError.
	self should: [ KSEncoding decode: #[ 65 ] with: 'UTF-16LE' ] raise: KSEncodingError
]

{ #category : 'tests' }
KSEncodingTest >> testDecoding [

	self assert: (self codesOf: #[ 65 ] in: 'ASCII') equals: #( 65 ).
	self assert: (self codesOf: #[ 16rC3 16rA9 ] in: 'UTF-8') equals: #( 16rE9 ).
	self assert: (self codesOf: #[ 16rE9 0 ] in: 'UTF-16LE') equals: #( 16rE9 ).
	self assert: (self codesOf: #[ 16rD8 16r3D 16rDE 16r00 ] in: 'UTF-16BE') equals: #( 16r1F600 ).
	self assert: (self codesOf: #[ 16r80 ] in: 'windows-1252') equals: #( 16r20AC ).
	self assert: (self codesOf: #[ 16r82 16rA0 ] in: 'Shift_JIS') equals: #( 16r3042 ).
	self assert: (self codesOf: #[ 16rC4 ] in: 'IBM437') equals: #( 16r2500 )
]

{ #category : 'tests' }
KSEncodingTest >> testUnknownEncoding [

	self should: [ KSEncoding decode: #[ 65 ] with: 'no-such-encoding' ] raise: KSUnknownEncodingError
]
