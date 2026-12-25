"
I say that bytes are not valid in the encoding of their field.

	KSEncoding decode: #[ 16rFF ] with: 'UTF-8'
"
Class {
	#name : 'KSEncodingError',
	#superclass : 'KSReadError',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}
