"
I say that an expression could not convert a value, such as `""12x"".to_i`.

	KSOperators integerFrom: '12x' radix: 10
"
Class {
	#name : 'KSConversionError',
	#superclass : 'KSReadError',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}
