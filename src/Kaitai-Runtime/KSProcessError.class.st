"
I say that a `process` routine could not transform the bytes of a field, or that no routine of that name exists. A routine written by hand raises me when its input is wrong:

	KSProcessError signal: 'the key is too short'
"
Class {
	#name : 'KSProcessError',
	#superclass : 'KSReadError',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}
