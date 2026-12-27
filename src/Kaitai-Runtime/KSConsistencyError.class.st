"
I report a field path, its description path and the reason a record cannot be written.

	[record ksCheck] on: KSConsistencyError do: [:error | error path]
"
Class {
	#name : 'KSConsistencyError',
	#superclass : 'KSError',
	#instVars : [
		'path',
		'location',
		'reason'
	],
	#category : 'Kaitai-Runtime-Writing',
	#package : 'Kaitai-Runtime',
	#tag : 'Writing'
}

{ #category : 'accessing' }
KSConsistencyError >> location [

	^ location
]

{ #category : 'accessing' }
KSConsistencyError >> messageText [

	^ String streamContents: [ :out | out << path << ' (' << location << ') ' << reason ]
]

{ #category : 'accessing' }
KSConsistencyError >> path [

	^ path
]

{ #category : 'accessing' }
KSConsistencyError >> path: aPath location: aLocation reason: aReason [

	path := aPath.
	location := aLocation.
	reason := aReason
]

{ #category : 'accessing' }
KSConsistencyError >> reason [

	^ reason
]
