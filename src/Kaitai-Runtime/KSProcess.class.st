"
I transform the bytes of a field that has a `process`. The class side has the routines every description may use: xor, rol, ror and zlib.

	KSProcess xor: #[ 1 2 3 ] with: 16rFF

Make a subclass for a routine of your own. It says its name in the class method #processName, finds the arguments of the description in `arguments`, and answers the new bytes from #decode:.

	MyAdder class >> processName
		^ 'my_adder'

	MyAdder >> decode: aByteArray
		^ aByteArray collect: [ :byte | byte + arguments first \\ 256 ]

A description then says `process: my_adder(5)`. Only subclasses of mine can be reached from a description.
"
Class {
	#name : 'KSProcess',
	#superclass : 'Object',
	#instVars : [
		'arguments'
	],
	#category : 'Kaitai-Runtime-Processes',
	#package : 'Kaitai-Runtime',
	#tag : 'Processes'
}

{ #category : 'processing' }
KSProcess class >> decode: bytes name: processName arguments: values session: session [

	processName = 'zlib' ifTrue: [ ^ self zlib: bytes session: session ].
	processName = 'xor' ifTrue: [ ^ self xor: bytes with: values first ].
	processName = 'rol' ifTrue: [ ^ self rol: bytes by: values first ].
	processName = 'ror' ifTrue: [ ^ self ror: bytes by: values first ].
	^ self process: bytes with: processName arguments: values
]

{ #category : 'testing' }
KSProcess class >> hasInverse: aName [

	^ (#( 'rol' 'ror' 'xor' 'zlib' ) includes: aName) or: [
		  (self named: aName) ifNil: [ false ] ifNotNil: [ :routine | routine canUnderstand: #encode: ] ]
]

{ #category : 'processing' }
KSProcess class >> inverse: bytes name: processName arguments: args [

	| dest routine |
	processName = 'xor' ifTrue: [ ^ self xor: bytes with: args first ].
	processName = 'rol' ifTrue: [ ^ self ror: bytes by: args first ].
	processName = 'ror' ifTrue: [ ^ self rol: bytes by: args first ].
	processName = 'zlib' ifTrue: [
			dest := ByteArray new writeStream.
			(ZLibWriteStream on: dest)
				nextPutAll: bytes;
				close.
			^ dest contents ].
	(self hasInverse: processName) ifFalse: [ KSProcessError signal: 'no inverse for ' , processName ].
	routine := (self named: processName) new setArguments: args.
	^ routine encode: bytes
]

{ #category : 'accessing' }
KSProcess class >> named: aName [
	"Answer the subclass that has this process name, or nil."

	^ self allSubclasses detect: [ :each | each processName = aName ] ifNone: [ nil ]
]

{ #category : 'processing' }
KSProcess class >> process: aByteArray with: aName arguments: anArray [
	"Transform bytes with a routine written in Pharo."

	| routine result |
	routine := self named: aName.
	routine ifNil: [ ^ KSProcessError signal: 'no subclass of KSProcess is named ' , aName ].
	result := (routine new setArguments: anArray) decode: aByteArray.
	^ result
]

{ #category : 'accessing' }
KSProcess class >> processName [
	"Answer the name descriptions use for me, or nil when they cannot."

	^ nil
]

{ #category : 'processing' }
KSProcess class >> rol: aByteArray by: anInteger [
	"Rotate the bits of every byte to the left."

	| count |
	count := anInteger \\ 8.
	^ aByteArray collect: [ :byte | ((byte bitShift: count) bitAnd: 255) + (byte bitShift: count - 8) ]
]

{ #category : 'processing' }
KSProcess class >> ror: aByteArray by: anInteger [
	"Rotate the bits of every byte to the right."

	^ self rol: aByteArray by: 0 - anInteger
]

{ #category : 'processing' }
KSProcess class >> xor: aByteArray with: aKey [
	"aKey is a byte, or a byte array that is repeated."

	| result size |
	result := ByteArray new: aByteArray size.
	aKey isInteger ifTrue: [
			(aKey between: 0 and: 255) ifFalse: [
				^ KSProcessError signal:
					  (String streamContents: [ :stream | stream << 'the xor key ' << aKey printString << ' is not a byte' ]) ].
			aByteArray withIndexDo: [ :byte :index | result at: index put: (byte bitXor: aKey) ].
			^ result ].
	size := aKey size.
	size = 0 ifTrue: [ ^ KSProcessError signal: 'the xor key is empty' ].
	aByteArray withIndexDo: [ :byte :index | result at: index put: (byte bitXor: (aKey at: index - 1 \\ size + 1)) ].
	^ result
]

{ #category : 'processing' }
KSProcess class >> zlib: aByteArray session: aSession [
	"Unpack bytes piece by piece. A few packed bytes can stand for gigabytes, so the session counts them."

	^ [
		  | packed |
		  packed := ZLibReadStream on: aByteArray.
		  ByteArray streamContents: [ :out |
				  [ packed atEnd ] whileFalse: [
						  | piece |
						  piece := packed next: 65536.
						  aSession countUnpackedBytes: piece size.
						  out nextPutAll: piece ] ] ]
		  on: Error
		  do: [ :error |
				  (error isKindOf: KSError)
					  ifTrue: [ error pass ]
					  ifFalse: [ KSProcessError signal: 'the zlib data is damaged' ] ]
]

{ #category : 'accessing' }
KSProcess >> arguments [
	"Answer the values between the parentheses of the description."

	^ arguments
]

{ #category : 'processing' }
KSProcess >> decode: aByteArray [
	"Answer the transformed bytes, as a ByteArray."

	^ self subclassResponsibility
]

{ #category : 'initialization' }
KSProcess >> setArguments: anArray [

	arguments := anArray
]
