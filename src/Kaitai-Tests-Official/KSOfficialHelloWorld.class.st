"
I read the type `hello_world` for official tests that take it as an opaque type: a type written in Pharo instead of a description. It is one byte.
"
Class {
	#name : 'KSOfficialHelloWorld',
	#superclass : 'KSStruct',
	#instVars : [
		'one'
	],
	#category : 'Kaitai-Tests-Official-Support',
	#package : 'Kaitai-Tests-Official',
	#tag : 'Support'
}

{ #category : 'accessing' }
KSOfficialHelloWorld class >> ksFields [

	^ #( 'one' #one )
]

{ #category : 'accessing' }
KSOfficialHelloWorld class >> ksyId [

	^ 'hello_world'
]

{ #category : 'reading' }
KSOfficialHelloWorld >> ksReadFields [

	ksField := 'one'.
	one := ksStream readU1
]

{ #category : 'accessing' }
KSOfficialHelloWorld >> one [

	^ one
]
