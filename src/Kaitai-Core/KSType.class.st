"
I am the type of a value in an expression. Types are computed when a description is loaded, so that a mistake is found before any data is read.

	KSIntegerType new combinedWith: KSFloatType new    ""a KSFloatType: the type of a choice between both""
	KSStringType new memberNamed: 'length'             ""the KSMember for .length""

My subclasses answer what a value of theirs can do: which members it has, and what it can be compared with. #memberNamed: is where a method of the expression language is defined.
"
Class {
	#name : 'KSType',
	#superclass : 'Object',
	#category : 'Kaitai-Core-Types',
	#package : 'Kaitai-Core',
	#tag : 'Types'
}

{ #category : 'comparing' }
KSType >> accepts: aType [
	"Answer whether a value of aType can be the argument for a parameter of my type."

	^ self class = aType class
]

{ #category : 'comparing' }
KSType >> canCompare: aType with: anOperator [
	"Answer whether a value of mine and one of aType can stand on the sides of a comparison."

	^ false
]

{ #category : 'casts' }
KSType >> castSelector [
	"Answer the message of KSOperators that checks a value which a description casts to me, or nil when every value will do."

	^ nil
]

{ #category : 'combining' }
KSType >> combinedWith: aType [
	"Answer the type of a value that has either my type or aType."

	^ self class = aType class
		  ifTrue: [ self combinedWithSame: aType ]
		  ifFalse: [ KSAnyType new ]
]

{ #category : 'combining' }
KSType >> combinedWithSame: aType [
	"aType is of my class."

	^ self
]

{ #category : 'accessing' }
KSType >> elementType [
	"Answer the type of the elements that an index gives, or nil when I have none."

	^ nil
]

{ #category : 'testing' }
KSType >> isAnyType [

	^ false
]

{ #category : 'testing' }
KSType >> isBooleanType [

	^ false
]

{ #category : 'testing' }
KSType >> isBytesType [

	^ false
]

{ #category : 'testing' }
KSType >> isEnumType [

	^ false
]

{ #category : 'testing' }
KSType >> isIntegerType [

	^ false
]

{ #category : 'testing' }
KSType >> isNumberType [

	^ false
]

{ #category : 'testing' }
KSType >> isStreamType [

	^ false
]

{ #category : 'testing' }
KSType >> isStringType [

	^ false
]

{ #category : 'testing' }
KSType >> isStructType [

	^ false
]

{ #category : 'accessing' }
KSType >> label [
	"Answer the words that name me in an error."

	^ self subclassResponsibility
]

{ #category : 'members' }
KSType >> memberNamed: aName [
	"Answer the KSMember for a name, or nil when my values do not have it."

	^ nil
]

{ #category : 'printing' }
KSType >> printOn: aStream [

	aStream << self label
]
