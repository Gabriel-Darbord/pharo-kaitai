"
I am an attribute or a method that a type gives to its values. I say how Pharo computes it: by a message to the value, or by an operation of KSOperators that takes the value first. The interpreter performs that message and the generator writes it.

	member := KSStringType new memberNamed: 'length'.
	member valueFor: 'abc' arguments: #()      ""3""

The messages are those written in my types; no text of a description becomes a selector.
"
Class {
	#name : 'KSMember',
	#superclass : 'Object',
	#instVars : [
		'selector',
		'isOperator',
		'argumentTypes',
		'defaults',
		'resultType',
		'wantsLiterals'
	],
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'instance creation' }
KSMember class >> forElementsNamed: aName type: aType [
	"Answer a member that byte arrays and arrays have in common, or nil."

	aName = 'size' ifTrue: [ ^ self operator: #sizeOf: answering: KSIntegerType new ].
	#( 'first' #firstOf: 'last' #lastOf: 'min' #minimumOf: 'max' #maximumOf: ) pairsDo: [ :member :operator |
		aName = member ifTrue: [ ^ self operator: operator answering: aType ] ].
	^ nil
]

{ #category : 'instance creation' }
KSMember class >> operator: aSelector answering: aType [
	"Answer a member that is an operation of KSOperators."

	^ self operator: aSelector arguments: #(  ) answering: aType
]

{ #category : 'instance creation' }
KSMember class >> operator: aSelector arguments: types answering: aType [

	^ self
		  operator: aSelector
		  arguments: types
		  defaults: #(  )
		  answering: aType
]

{ #category : 'instance creation' }
KSMember class >> operator: aSelector arguments: types defaults: expressions answering: aType [
	"The default expressions take the place of the last arguments when those are left out."

	^ self new
		  setSelector: aSelector
		  isOperator: true
		  arguments: types
		  defaults: expressions
		  answering: aType
]

{ #category : 'instance creation' }
KSMember class >> send: aSelector answering: aType [
	"Answer a member that is a message to the value."

	^ self new
		  setSelector: aSelector
		  isOperator: false
		  arguments: #(  )
		  defaults: #(  )
		  answering: aType
]

{ #category : 'initialization' }
KSMember >> beLiteral [
	"My arguments have to be literals, because they decide what is loaded with the description."

	wantsLiterals := true
]

{ #category : 'testing' }
KSMember >> isField [

	^ false
]

{ #category : 'testing' }
KSMember >> isLiteral [

	^ false
]

{ #category : 'testing' }
KSMember >> isNamed [
	"Answer whether I am a field that is only known by its name."

	^ false
]

{ #category : 'testing' }
KSMember >> isOperator [
	"Answer whether KSOperators computes me, with the value as first argument."

	^ isOperator
]

{ #category : 'resolving' }
KSMember >> resolveArguments: expressions in: aScope [
	"Answer all my arguments, after checking those that are written."

	| missing |
	missing := argumentTypes size - expressions size.
	(missing between: 0 and: defaults size) ifFalse: [
			^ KSExpressionError signal: (String streamContents: [ :stream |
					   stream << 'expected ' << argumentTypes size printString << ' arguments, found ' << expressions size printString ]) ].
	expressions with: (argumentTypes first: expressions size) do: [ :each :type |
			(type accepts: (each resolveIn: aScope)) ifFalse: [
					^ KSExpressionError signal:
						  (String streamContents: [ :stream | stream << 'expected ' << type label << ' as argument, found ' << each type label ]) ].
			(wantsLiterals and: [ each isLiteral not ]) ifTrue: [
				^ KSExpressionError signal: 'expected a text written between quotes as argument' ] ].
	^ expressions , (defaults last: missing)
]

{ #category : 'accessing' }
KSMember >> selector [

	^ selector
]

{ #category : 'initialization' }
KSMember >> setSelector: aSelector isOperator: aBoolean arguments: types defaults: expressions answering: aType [

	selector := aSelector.
	isOperator := aBoolean.
	argumentTypes := types.
	defaults := expressions.
	resultType := aType.
	wantsLiterals := false
]

{ #category : 'accessing' }
KSMember >> sizeInBits [

	^ nil
]

{ #category : 'evaluating' }
KSMember >> valueFor: aValue [

	^ self valueFor: aValue arguments: #(  )
]

{ #category : 'evaluating' }
KSMember >> valueFor: aValue arguments: anArray [

	isOperator ifFalse: [ ^ aValue perform: selector ].
	^ anArray isEmpty
		  ifTrue: [ KSOperators perform: selector with: aValue ]
		  ifFalse: [ KSOperators perform: selector withArguments: { aValue } , anArray ]
]

{ #category : 'accessing' }
KSMember >> valueType [

	^ resultType
]
