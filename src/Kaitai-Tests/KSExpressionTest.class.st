"
I check values, types and mistakes of expressions. Each one is the value of an instance in a small description.
"
Class {
	#name : 'KSExpressionTest',
	#superclass : 'TestCase',
	#category : 'Kaitai-Tests',
	#package : 'Kaitai-Tests'
}

{ #category : 'running' }
KSExpressionTest >> assert: aString is: aValue [

	self assert: (((self describe: aString) readBytes: #[ 5 65 66 1 2 3 ]) valueAt: 'result') equals: aValue
]

{ #category : 'running' }
KSExpressionTest >> assertRefused: aString saying: aText [

	self should: [ self describe: aString ] raise: KSDescriptionError withExceptionDo: [ :error |
			| problem |
			problem := error problems first.
			self assert: problem path equals: '/instances/result/value'.
			self assert: (problem text includesSubstring: aText) description: problem text ]
]

{ #category : 'running' }
KSExpressionTest >> describe: aString [

	^ KSDescription fromString: 'meta:
  id: sample
  endian: be
seq:
  - {id: n, type: u1}
  - {id: text, type: str, size: 2, encoding: ASCII}
  - {id: items, type: u1, repeat: eos}
types:
  fixed:
    seq:
      - {id: a, type: u2}
      - {id: b, type: b3}
  open:
    seq:
      - {id: a, type: u1, repeat: eos}
enums:
  animal: {1: cat, 2: dog}
instances:
  result:
    value: ' , aString printString
]

{ #category : 'tests' }
KSExpressionTest >> testArrays [

	self assert: 'items.size' is: 3.
	self assert: 'items.max + items.min' is: 4.
	self assert: 'items[1]' is: 2.
	self assert: 'items.first' is: 1.
	self assert: '[1, 2] == [1, 2]' is: true.
	self assert: '[1, 2]' is: #[ 1 2 ].
	self assert: '[1, 1000]' is: #( 1 1000 )
]

{ #category : 'tests' }
KSExpressionTest >> testDivisionRoundsDown [

	self assert: '-7 / 2' is: -4.
	self assert: '-7 % 3' is: 2.
	self assert: '7.0 / 2' is: 3.5
]

{ #category : 'tests' }
KSExpressionTest >> testEnums [

	self assert: 'animal::dog.to_i' is: 2.
	self assert: 'animal::cat == animal::cat' is: true.
	self assertRefused: 'animal::cow' saying: 'cow'
]

{ #category : 'tests' }
KSExpressionTest >> testInterpolation [

	self assert: 'f"n={n} {text}"' is: 'n=5 AB'
]

{ #category : 'tests' }
KSExpressionTest >> testMistakesInTheText [

	self assertRefused: '1 +' saying: 'expected'.
	self assertRefused: '(1' saying: 'expected'.
	self assertRefused: '1 $ 2' saying: '$'.
	self assertRefused: '1 < 2 < 3' saying: ''
]

{ #category : 'tests' }
KSExpressionTest >> testMistakesInTypes [

	self assertRefused: 'n + text' saying: '+'.
	self assertRefused: 'text * 2' saying: '*'.
	self assertRefused: 'n ? 1 : 2' saying: 'boolean'.
	self assertRefused: 'nothing' saying: 'nothing'.
	self assertRefused: 'n.length' saying: 'length'
]

{ #category : 'tests' }
KSExpressionTest >> testNothingButTheLanguageCanBeCalled [
	"A name in a description never becomes a message to a Pharo object."

	#( 'n.halt' 'n.class' '_io.session' '_root.ksStream' 'text.asSymbol' 'Smalltalk' 'n.as<Smalltalk>' ) do: [ :each |
		self should: [ self describe: each ] raise: KSDescriptionError description: each ]
]

{ #category : 'tests' }
KSExpressionTest >> testNumbers [

	self assert: '0xff' is: 255.
	self assert: '0b1010_0001' is: 161.
	self assert: '0o17' is: 15.
	self assert: '1_000' is: 1000.
	self assert: '1.5e2' is: 150.0
]

{ #category : 'tests' }
KSExpressionTest >> testPrecedence [

	self assert: '1 + 2 * 3' is: 7.
	self assert: '1 | 2 == 3' is: true.
	self assert: '1 << 2 + 1' is: 8.
	self assert: '-n + 1' is: -4.
	self assert: 'not n == 5 or true' is: true.
	self assert: 'n > 3 ? 1 : 2' is: 1
]

{ #category : 'tests' }
KSExpressionTest >> testSizeOf [

	self assert: 'sizeof<u4>' is: 4.
	self assert: 'bitsizeof<fixed>' is: 19.
	self assert: 'sizeof<fixed>' is: 3.
	self assertRefused: 'sizeof<open>' saying: 'size'
]

{ #category : 'tests' }
KSExpressionTest >> testSizeOfAValueWithoutAFixedSize [
	"This is the mistake of `expr_sizeof_value_dynamic3`, a case of the official tests that is left out."

	self assertRefused: 'items._sizeof' saying: 'size'
]

{ #category : 'tests' }
KSExpressionTest >> testStrings [

	self assert: 'text + "!"' is: 'AB!'.
	self assert: 'text.length' is: 2.
	self assert: 'text.reverse' is: 'BA'.
	self assert: 'text.substring(1, 2)' is: 'B'.
	self assert: '"101".to_i(2)' is: 5.
	self assert: 'n.to_s' is: '5'.
	self assert: '"a" < "b"' is: true
]
