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
	name = 'zlib' ifTrue: [ ^ KSProcess zlib: aByteArray session: aStruct ksStream session ].
	values := arguments collect: [ :each | KSOperators present: (each evaluateIn: aStruct) ].
	name = 'xor' ifTrue: [ ^ KSProcess xor: aByteArray with: values first ].
	name = 'rol' ifTrue: [ ^ KSProcess rol: aByteArray by: values first ].
	name = 'ror' ifTrue: [ ^ KSProcess ror: aByteArray by: values first ].
	^ KSProcess process: aByteArray with: name arguments: values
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
