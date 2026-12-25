"
I am the root of the errors of this library. Handle me to handle all of them, those of a description that does not load and those of data that does not match.

	[ description readBytes: #[ 1 2 3 ] ]
		on: KSError
		do: [ :error | error messageText ]
"
Class {
	#name : 'KSError',
	#superclass : 'Error',
	#category : 'Kaitai-Runtime-Errors',
	#package : 'Kaitai-Runtime',
	#tag : 'Errors'
}
