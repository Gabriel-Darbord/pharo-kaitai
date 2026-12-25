"
I hold, on my class side, the operations of the expression language that Pharo does in another way or does not have. The interpreter and the generated classes both send them, which is why they give the same answers.

	KSOperators compare: 'B' with: 'a'.                 ""-1, the order of the code points""
	KSOperators integerFrom: '-7f' radix: 16.           ""-127""
	KSOperators substringOf: 'kaitai' from: 1 to: 3     ""'ai'""

I signal a KSReadError when an operation has no answer.
"
Class {
	#name : 'KSOperators',
	#superclass : 'Object',
	#category : 'Kaitai-Runtime-Expressions',
	#package : 'Kaitai-Runtime',
	#tag : 'Expressions'
}

{ #category : 'converting' }
KSOperators class >> bytesFrom: aCollection [
	"Answer the byte array of the elements of an array literal."

	aCollection do: [ :each |
		(each between: 0 and: 255) ifFalse: [ ^ KSEvaluationError signal: each printString , ' is not a byte' ] ].
	^ ByteArray withAll: aCollection
]

{ #category : 'casts' }
KSOperators class >> cast: anObject to: aString when: aBoolean [
	"A cast changes no value. The description claims a type there that only the data can confirm."

	^ (aBoolean or: [ anObject isNil ])
		  ifTrue: [ anObject ]
		  ifFalse: [
				  KSEvaluationError signal: (String streamContents: [ :stream |
						   stream << 'a cast expects ' << aString << ', found ' << (anObject printString truncateWithElipsisTo: 80) ]) ]
]

{ #category : 'casts' }
KSOperators class >> castToArray: anObject [

	^ self
		  cast: anObject
		  to: 'an array'
		  when: (anObject isCollection and: [ (anObject isString or: [ anObject isKindOf: ByteArray ]) not ])
]

{ #category : 'casts' }
KSOperators class >> castToBoolean: anObject [

	^ self cast: anObject to: 'a boolean' when: (anObject == true or: [ anObject == false ])
]

{ #category : 'casts' }
KSOperators class >> castToBytes: anObject [

	^ self cast: anObject to: 'bytes' when: (anObject isKindOf: ByteArray)
]

{ #category : 'casts' }
KSOperators class >> castToFloat: anObject [

	^ self cast: anObject to: 'a number' when: anObject isNumber
]

{ #category : 'casts' }
KSOperators class >> castToInteger: anObject [

	(anObject isKindOf: KSEnumValue) ifTrue: [ ^ anObject value ].
	^ self cast: anObject to: 'an integer' when: anObject isInteger
]

{ #category : 'casts' }
KSOperators class >> castToStream: anObject [

	^ self cast: anObject to: 'a stream' when: (anObject isKindOf: KSStream)
]

{ #category : 'casts' }
KSOperators class >> castToString: anObject [

	^ self cast: anObject to: 'a text' when: anObject isString
]

{ #category : 'casts' }
KSOperators class >> castToStruct: anObject [

	^ self cast: anObject to: 'a structure' when: (anObject isKindOf: KSStruct)
]

{ #category : 'comparing' }
KSOperators class >> compare: a with: b [
	"Answer -1, 0 or 1 for the order of two texts by code points, or of two byte arrays. Pharo orders texts in another way."

	| sizeA sizeB |
	sizeA := self sizeOf: a.
	sizeB := self sizeOf: b.
	1 to: (sizeA min: sizeB) do: [ :index |
			| left right |
			left := (a at: index) asInteger.
			right := (b at: index) asInteger.
			left = right ifFalse: [
					^ left < right
						  ifTrue: [ -1 ]
						  ifFalse: [ 1 ] ] ].
	^ (sizeA - sizeB) sign
]

{ #category : 'texts' }
KSOperators class >> concatenate: aString with: anotherString [

	^ (self present: aString) , (self present: anotherString)
]

{ #category : 'arithmetic' }
KSOperators class >> divide: a by: b [
	"Two integers give an integer, rounded down. Any float gives a float."

	(a isInteger and: [ b isInteger ]) ifTrue: [ ^ a // b ].
	^ a asFloat / b asFloat
]

{ #category : 'arithmetic' }
KSOperators class >> divideFloat: a by: b [
	"A number whose type is float can still be an integer, as in `is_known ? size : 100.0`."

	^ a asFloat / b asFloat
]

{ #category : 'elements' }
KSOperators class >> elementOf: aCollection at: anInteger [
	"Answer an element, counted from 0."

	| size |
	size := self sizeOf: aCollection.
	(anInteger between: 0 and: size - 1) ifFalse: [
			^ KSEvaluationError signal: (String streamContents: [ :stream |
					   stream << 'the index ' << anInteger printString << ' is outside of ' << size printString << ' elements' ]) ].
	^ aCollection at: anInteger + 1
]

{ #category : 'private' }
KSOperators class >> failConverting: aString radix: radix [

	^ KSConversionError signal: (String streamContents: [ :stream |
			   stream << (aString printString truncateWithElipsisTo: 80) << ' is not an integer in base ' << radix printString ])
]

{ #category : 'elements' }
KSOperators class >> firstOf: aCollection [

	^ self elementOf: aCollection at: 0
]

{ #category : 'converting' }
KSOperators class >> integerFrom: aString radix: radix [
	"Answer the integer a text stands for: digits only, with a sign or not. Nothing else is accepted."

	| digits result |
	(radix between: 2 and: 36) ifFalse: [ ^ self failConverting: aString radix: radix ].
	digits := self present: aString.
	(digits isNotEmpty and: [ '+-' includes: digits first ]) ifTrue: [ digits := digits allButFirst ].
	digits isEmpty ifTrue: [ ^ self failConverting: aString radix: radix ].
	result := 0.
	digits do: [ :each |
			| digit |
			digit := each digitValue.
			(digit between: 0 and: radix - 1) ifFalse: [ ^ self failConverting: aString radix: radix ].
			result := result * radix + digit ].
	^ aString first = $-
		  ifTrue: [ 0 - result ]
		  ifFalse: [ result ]
]

{ #category : 'converting' }
KSOperators class >> integerFromBoolean: aBoolean [

	^ aBoolean
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'converting' }
KSOperators class >> integerFromEnum: anObject [
	"A value that no member of the enumeration has is an integer already."

	^ anObject isInteger
		  ifTrue: [ anObject ]
		  ifFalse: [ (self present: anObject) value ]
]

{ #category : 'private' }
KSOperators class >> is: a before: b [

	a isNumber ifTrue: [ ^ a < b ].
	^ (self compare: a with: b) < 0
]

{ #category : 'texts' }
KSOperators class >> join: anArray [
	"Answer the text made of texts and integers."

	^ String streamContents: [ :out |
			  anArray do: [ :each |
					  out nextPutAll: (each isString
							   ifTrue: [ each ]
							   ifFalse: [ self textFromInteger: each ]) ] ]
]

{ #category : 'enumerations' }
KSOperators class >> keyOf: anObject [
	"Answer the integer to compare with the members of an enumeration. nil is equal to none."

	^ (anObject isKindOf: KSEnumValue)
		  ifTrue: [ anObject value ]
		  ifFalse: [ anObject ]
]

{ #category : 'elements' }
KSOperators class >> lastOf: aCollection [

	^ self elementOf: aCollection at: (self sizeOf: aCollection) - 1
]

{ #category : 'elements' }
KSOperators class >> maximumOf: aCollection [

	^ aCollection inject: (self firstOf: aCollection) into: [ :result :each |
			  (self is: result before: each)
				  ifTrue: [ each ]
				  ifFalse: [ result ] ]
]

{ #category : 'elements' }
KSOperators class >> minimumOf: aCollection [

	^ aCollection inject: (self firstOf: aCollection) into: [ :result :each |
			  (self is: each before: result)
				  ifTrue: [ each ]
				  ifFalse: [ result ] ]
]

{ #category : 'arithmetic' }
KSOperators class >> modulo: a by: b [
	"The result has the sign of b."

	^ (a isInteger and: [ b isInteger ])
		  ifTrue: [ a \\ b ]
		  ifFalse: [ self moduloFloat: a asFloat by: b asFloat ]
]

{ #category : 'private' }
KSOperators class >> moduloFloat: a by: b [
	"Answer the exact remainder. The one of Pharo goes through a rounded quotient, and fails when that is not a finite number."

	b isZero ifTrue: [ ^ KSEvaluationError signal: 'division by zero' ].
	(a isNaN or: [ a isInfinite or: [ b isNaN ] ]) ifTrue: [ ^ Float nan ].
	b isInfinite ifTrue: [
			^ (a isZero or: [ a sign = b sign ])
				  ifTrue: [ a ]
				  ifFalse: [ b ] ].
	^ (a asTrueFraction \\ b asTrueFraction) asFloat
]

{ #category : 'private' }
KSOperators class >> present: anObject [

	^ anObject ifNil: [ KSEvaluationError signal: 'an expression uses a field that is not there' ]
]

{ #category : 'texts' }
KSOperators class >> reverse: aString [

	^ (self present: aString) reversed
]

{ #category : 'arithmetic' }
KSOperators class >> shiftLeft: a by: b [
	"A count from damaged data must not fill the memory with one number."

	b < 0 ifTrue: [ ^ KSEvaluationError signal: 'a shift by the negative number ' , b printString ].
	b > 65536 ifTrue: [
		^ KSLimitError signal: (String streamContents: [ :stream | stream << 'a shift by ' << b printString << ' bits' ]) ].
	^ a bitShift: b
]

{ #category : 'arithmetic' }
KSOperators class >> shiftRight: a by: b [

	b < 0 ifTrue: [ ^ KSEvaluationError signal: 'a shift by the negative number ' , b printString ].
	^ a bitShift: 0 - b
]

{ #category : 'elements' }
KSOperators class >> sizeOf: anObject [
	"nil answers 0 to #size, but a field that is not there has no size."

	^ (self present: anObject) size
]

{ #category : 'texts' }
KSOperators class >> substringOf: aString from: start to: end [
	"Answer the characters from start, counted from 0, up to but without end. Characters behind the end of the text are left out, so the answer is empty when start is not before end."

	| last |
	(start < 0 or: [ end < 0 ]) ifTrue: [
			^ KSEvaluationError signal:
				  (String streamContents: [ :stream | stream << 'a substring from ' << start printString << ' to ' << end printString ]) ].
	last := end min: (self sizeOf: aString).
	^ start < last
		  ifTrue: [ aString copyFrom: start + 1 to: last ]
		  ifFalse: [ '' ]
]

{ #category : 'texts' }
KSOperators class >> textFrom: aByteArray encoding: aName [

	^ KSEncoding decode: (self present: aByteArray) with: aName
]

{ #category : 'texts' }
KSOperators class >> textFromInteger: anInteger [

	^ (self present: anInteger) printString
]

{ #category : 'arithmetic' }
KSOperators class >> truncate: aFloat [
	"Answer the integer part."

	aFloat isInteger ifTrue: [ ^ aFloat ].
	(aFloat isNaN or: [ aFloat isInfinite ]) ifTrue: [ ^ KSEvaluationError signal: aFloat printString , ' has no integer part' ].
	^ aFloat truncated
]

{ #category : 'validating' }
KSOperators class >> validate: aValue anyOf: anArray [

	(anArray includes: aValue) ifFalse: [ KSValidationNotAnyOfError signalValue: aValue expected: anArray ]
]

{ #category : 'validating' }
KSOperators class >> validate: aValue atLeast: expected [

	(self is: aValue before: expected) ifTrue: [ KSValidationLessThanError signalValue: aValue expected: expected ]
]

{ #category : 'validating' }
KSOperators class >> validate: aValue atMost: expected [

	(self is: expected before: aValue) ifTrue: [ KSValidationGreaterThanError signalValue: aValue expected: expected ]
]

{ #category : 'validating' }
KSOperators class >> validate: aValue equals: expected [

	aValue = expected ifFalse: [ KSValidationNotEqualError signalValue: aValue expected: expected ]
]

{ #category : 'validating' }
KSOperators class >> validate: aValue when: aBoolean expression: aString [

	aBoolean ifFalse: [ KSValidationExpressionError signalValue: aValue expected: aString ]
]

{ #category : 'validating' }
KSOperators class >> validateInEnum: aValue [
	"The value of an enumeration that has no member for it is still an integer."

	aValue isInteger ifTrue: [ KSValidationNotInEnumError signalValue: aValue expected: 'the enumeration' ]
]

{ #category : 'structures' }
KSOperators class >> valueOf: aName in: aStruct [
	"Answer a field of a structure whose type no description knows."

	^ (self present: aStruct) at: aName ifAbsent: [
			  KSEvaluationError signal:
				  (String streamContents: [ :stream | stream << 'the type ' << aStruct ksTypeName << ' has no field ' << aName ]) ]
]
