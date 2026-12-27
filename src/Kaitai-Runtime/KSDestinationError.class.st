"
I report a failed transfer after a successful check. A stream can already contain part of the output.

	[record ksWriteOn: stream] on: KSDestinationError do: [:e | e messageText]
"
Class {
	#name : 'KSDestinationError',
	#superclass : 'KSError',
	#category : 'Kaitai-Runtime-Writing',
	#package : 'Kaitai-Runtime',
	#tag : 'Writing'
}
