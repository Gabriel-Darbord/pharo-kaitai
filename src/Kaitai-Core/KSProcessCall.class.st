"
I am the `process` of a field: the name of a routine and the expressions for its arguments.
"
Class {
	#name : 'KSProcessCall',
	#superclass : 'Object',
	#instVars : [
		'name',
		'arguments',
		'path'
	],
	#category : 'Kaitai-Core-Readers',
	#package : 'Kaitai-Core',
	#tag : 'Readers'
}

{ #category : 'accessing' }
KSProcessCall >> arguments [

	^ arguments
]

{ #category : 'reading' }
KSProcessCall >> bytesFrom: aByteArray in: aStruct [
	"Answer the bytes that the routine makes from those of the data."

	| values |
	values := arguments collect: [ :each | KSOperators present: (each evaluateIn: aStruct) ].
	^ KSProcess
		  decode: aByteArray
		  name: name
		  arguments: values
		  session: aStruct ksStream session
]

{ #category : 'checking' }
KSProcessCall >> checkIn: aScope [

	aScope report: path during: [
			| types |
			types := arguments collect: [ :each | each resolveIn: aScope ].
			self isBuiltIn ifTrue: [ self checkTypes: types ] ]
]

{ #category : 'checking' }
KSProcessCall >> checkTypes: types [

	| count |
	count := name = 'zlib'
		         ifTrue: [ 0 ]
		         ifFalse: [ 1 ].
	types size = count ifFalse: [
			^ KSExpressionError signal: (String streamContents: [ :stream |
					   stream << 'expected ' << count printString << ' arguments for ' << name << ', found ' << types size printString ]) ].
	types do: [ :each |
			(each isIntegerType or: [ name = 'xor' and: [ each isBytesType ] ]) ifFalse: [
				^ KSExpressionError signal: (String streamContents: [ :stream | stream << each label << ' is no argument for ' << name ]) ] ]
]

{ #category : 'testing' }
KSProcessCall >> isBuiltIn [

	^ #( 'xor' 'rol' 'ror' 'zlib' ) includes: name
]

{ #category : 'accessing' }
KSProcessCall >> name [

	^ name
]

{ #category : 'initialization' }
KSProcessCall >> setTypeName: aTypeName path: aString [

	name := '.' join: aTypeName names.
	arguments := aTypeName arguments.
	path := aString
]
