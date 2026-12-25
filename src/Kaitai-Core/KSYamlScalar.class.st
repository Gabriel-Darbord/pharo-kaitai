"
I am a scalar of a YAML text. I keep the text as it was written, and #value answers what it stands for by the rules of YAML 1.1, which the descriptions rely on: `0x10` is 16, `yes` is true, `~` is nil, and `""1""` between quotes stays a text.

	(KSYamlReader read: '0x10') value    ""16""
	(KSYamlReader read: '0x10') text     ""'0x10'""
"
Class {
	#name : 'KSYamlScalar',
	#superclass : 'KSYamlNode',
	#instVars : [
		'text',
		'isPlain'
	],
	#category : 'Kaitai-Core-Yaml',
	#package : 'Kaitai-Core',
	#tag : 'Yaml'
}

{ #category : 'private' }
KSYamlScalar >> floatValue [
	"Answer the float I stand for, or nil. YAML 1.1 wants a point in it, and a sign in its exponent."

	| digits |
	digits := text copyWithout: $_.
	(digits matchesRegex: '[-+]?([0-9]+\.[0-9]*|\.[0-9]+)([eE][-+][0-9]+)?') ifFalse: [ ^ nil ].
	^ KSNumberText float: digits
]

{ #category : 'private' }
KSYamlScalar >> integerValue [
	"Answer the integer I stand for, or nil."

	| digits radix value |
	digits := text copyWithout: $_.
	(digits isNotEmpty and: [ '+-' includes: digits first ]) ifTrue: [ digits := digits allButFirst ].
	(digits isNotEmpty and: [ digits first isDigit ]) ifFalse: [ ^ nil ].
	radix := 10.
	digits = '0' ifFalse: [
			digits first = $0 ifTrue: [
					radix := 8.
					digits := digits allButFirst.
					(digits beginsWith: 'x') ifTrue: [ radix := 16 ].
					(digits beginsWith: 'b') ifTrue: [ radix := 2 ].
					radix = 8 ifFalse: [ digits := digits allButFirst ] ] ].
	digits ifEmpty: [ ^ nil ].
	value := 0.
	digits do: [ :each |
			(each digitValue between: 0 and: radix - 1) ifFalse: [ ^ nil ].
			value := value * radix + each digitValue ].
	^ text first = $-
		  ifTrue: [ 0 - value ]
		  ifFalse: [ value ]
]

{ #category : 'testing' }
KSYamlScalar >> isNull [

	^ isPlain and: [ #( '' '~' 'null' 'Null' 'NULL' ) includes: text ]
]

{ #category : 'testing' }
KSYamlScalar >> isScalar [

	^ true
]

{ #category : 'testing' }
KSYamlScalar >> isText [

	^ isPlain not or: [ self value isString ]
]

{ #category : 'accessing' }
KSYamlScalar >> kind [

	self isNull ifTrue: [ ^ 'nothing' ].
	^ text printString truncateWithElipsisTo: 60
]

{ #category : 'private' }
KSYamlScalar >> plainText: aString [
	"YAML 1.1 has more than one word for a boolean. A member of an enumeration that is written `on` is named `true`, as with the official compiler."

	(#( 'true' 'True' 'TRUE' 'yes' 'Yes' 'YES' 'on' 'On' 'ON' ) includes: aString) ifTrue: [ ^ 'true' ].
	(#( 'false' 'False' 'FALSE' 'no' 'No' 'NO' 'off' 'Off' 'OFF' ) includes: aString) ifTrue: [ ^ 'false' ].
	^ aString
]

{ #category : 'accessing' }
KSYamlScalar >> text [
	"Answer what is written, without the quotes. Every word for a boolean is `true` or `false`."

	^ text
]

{ #category : 'initialization' }
KSYamlScalar >> text: aString isPlain: aBoolean [

	isPlain := aBoolean.
	text := aBoolean
		        ifTrue: [ self plainText: aString ]
		        ifFalse: [ aString ]
]

{ #category : 'accessing' }
KSYamlScalar >> value [
	"Quotes make a text of everything. Without them, the form decides."

	isPlain ifFalse: [ ^ text ].
	self isNull ifTrue: [ ^ nil ].
	text = 'true' ifTrue: [ ^ true ].
	text = 'false' ifTrue: [ ^ false ].
	(text first isDigit or: [ '+-.' includes: text first ]) ifFalse: [ ^ text ].
	^ self integerValue ifNil: [ self floatValue ifNil: [ text ] ]
]
