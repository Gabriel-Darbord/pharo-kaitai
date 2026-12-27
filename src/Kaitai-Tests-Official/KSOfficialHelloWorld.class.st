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

{ #category : 'description' }
KSOfficialHelloWorld class >> ksFields [

	^ #( 'one' #one )
]

{ #category : 'description' }
KSOfficialHelloWorld class >> ksyId [

	^ 'hello_world'
]

{ #category : 'writing' }
KSOfficialHelloWorld >> ksLayout [

	^ { (Dictionary newFrom: {
			   (#kind -> #sequence).
			   (#name -> 'one').
			   (#location -> 'hello_world/seq/0').
			   (#condition -> nil).
			   (#rules -> #(  )).
			   (#reader -> (Dictionary newFrom: {
					     (#kind -> #number).
					     (#format -> $U).
					     (#width -> 8).
					     (#big -> true) })) }) }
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
