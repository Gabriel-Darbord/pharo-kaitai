"
I read one value of a field. There is a subclass for every kind of type.

	reader valueIn: aStruct from: aStream

aStruct gives the values my expressions need. I am made by KSDescriptionBuilder with names in me; #linkIn: finds the types behind them, and #checkIn: checks my expressions.
"
Class {
	#name : 'KSReader',
	#superclass : 'Object',
	#category : 'Kaitai-Core-Readers',
	#package : 'Kaitai-Core',
	#tag : 'Readers'
}

{ #category : 'accessing' }
KSReader class >> missing [
	"Answer what a reader gives when a field has no value. It must be something no data can be, so it is this class."

	^ KSReader
]

{ #category : 'visiting' }
KSReader >> acceptGenerator: aGenerator [

	^ self subclassResponsibility
]

{ #category : 'initialization' }
KSReader >> beInteger [
	"What I read is the number of a member of an enumeration."

	
]

{ #category : 'testing' }
KSReader >> canMiss [
	"Answer whether some data makes me answer the marker `missing`."

	^ false
]

{ #category : 'checking' }
KSReader >> checkIn: aScope naming: aString [
	"Check my expressions. A field that is only my size should be named aString."

	
]

{ #category : 'testing' }
KSReader >> isStructReader [
	"Answer whether I always read a structure of one type."

	^ false
]

{ #category : 'checking' }
KSReader >> linkIn: aScope [
	"Find the types and enumerations I name."

	
]

{ #category : 'accessing' }
KSReader >> sizeInBits [
	"Answer how much I always read, or nil when the data decides it."

	^ nil
]

{ #category : 'testing' }
KSReader >> startsAtByte [
	"Answer whether I skip the bits that are left of the current byte."

	^ true
]

{ #category : 'reading' }
KSReader >> valueIn: aStruct from: aStream [
	"Read one value for a field of aStruct."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
KSReader >> valueType [
	"Answer the KSType of what I read."

	^ self subclassResponsibility
]
