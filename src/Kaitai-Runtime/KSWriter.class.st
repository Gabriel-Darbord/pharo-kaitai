"
I check the fields of a record and stage output in bounded buffers. I use the same layouts for generated and interpreted records.

	KSWriter new bytesOf: record size: nil
"
Class {
	#name : 'KSWriter',
	#superclass : 'Object',
	#instVars : [
		'buffers',
		'depth',
		'budget',
		'cleanup',
		'views',
		'visited',
		'viewCount',
		'framing',
		'positioned',
		'stagedSources'
	],
	#category : 'Kaitai-Runtime-Writing',
	#package : 'Kaitai-Runtime',
	#tag : 'Writing'
}

{ #category : 'writing' }
KSWriter >> absent: field of: struct [

	| name |
	name := field at: #name.
	(struct ksHasRead: name) ifFalse: [ ^ self ].
	(struct ksDefault: name) ifFalse: [ self error: 'field must be absent' ].
	self
		stage: nil
		default: nil
		for: name
		of: struct
]

{ #category : 'writing' }
KSWriter >> attempt: root size: length [

	| result |
	result := self withBufferFor: root size: length do: [ :buffer |
			          | bytes |
			          self write: root on: buffer.
			          bytes := buffer finish: root ksOriginalEnd.
			          framing isStable ifFalse: [ ^ nil ].
			          self verify: root bytes: bytes.
			          framing commitCounts.
			          bytes ].
	stagedSources ifEmpty: [ ^ result ].
	"Publish only after cleanup restores the temporary cursors. Keep the bounded output independent of lazy reads."
	stagedSources keysAndValuesDo: [ :child :verified | child ksPublishSource: verified ].
	^ result copy
]

{ #category : 'writing' }
KSWriter >> bits: item reader: reader on: buffer [

	| number |
	number := item.
	(reader at: #boolean) ifTrue: [
			(#( true false ) includes: item) ifFalse: [ self error: 'expected a boolean' ].
			number := item
				          ifTrue: [ 1 ]
				          ifFalse: [ 0 ] ].
	buffer bits: number width: (reader at: #width) big: (reader at: #big)
]

{ #category : 'writing' }
KSWriter >> bufferFor: struct size: size [

	| buffer stream |
	stream := struct ksStream.
	stream size > budget value ifTrue: [ self error: 'source exceeds write limit' ].
	buffer := KSWriteBuffer new source: stream contents limit: size budget: budget.
	size ifNotNil: [
			stream writingSize: size.
			cleanup add: [ stream writingSize: nil ] ].
	buffers at: stream put: buffer.
	^ buffer
]

{ #category : 'writing' }
KSWriter >> bytes: item reader: reader [

	item size > 67108864 ifTrue: [ self error: 'byte allocation limit' ].
	reader at: #encoding ifPresent: [ :encoding |
			(item isString and: [ item size <= 16777216 ]) ifFalse: [ self error: 'invalid or oversized text' ].
			^ (KSEncoding named: encoding) encode: item ].
	(item isKindOf: ByteArray) ifFalse: [ self error: 'expected bytes' ].
	^ item
]

{ #category : 'writing' }
KSWriter >> bytesOf: root size: length [
	"A later positioned write can grow a delimited child. Restage with the observed lengths before checking the result."

	framing := KSWriteFraming new.
	8 timesRepeat: [
			| result |
			result := self attempt: root size: length.
			result ifNotNil: [ ^ result ] ].
	self error: 'variable field lengths did not stabilize'
]

{ #category : 'writing' }
KSWriter >> check: child reader: reader of: struct [

	| type |
	type := (reader at: #type) ifNil: [ KSStruct named: (reader at: #opaque) ].
	((reader at: #type) ifNil: [ child class ] ifNotNil: [ child ksIdentity ]) == type ifFalse: [ self error: 'wrong selected type' ].
	child ksOwner == struct ifFalse: [ self error: 'wrong owner' ].
	child ksParent == (struct ksParentFor: reader) ifFalse: [ self error: 'wrong parent' ].
	child ksRoot == (struct ksRootFor: reader child: child) ifFalse: [ self error: 'wrong root' ].
	(reader at: #type) ifNotNil: [ child ksParameters = (struct ksArgumentsFor: reader) ifFalse: [ self error: 'wrong parameters' ] ].
	child ksLittleEndian: struct ksByteOrder
]

{ #category : 'writing' }
KSWriter >> checkBytes: bytes reader: reader space: free [

	| term pad index |
	term := reader at: #term.
	pad := reader at: #pad.
	term ifNotNil: [
			index := (KSStream on: bytes) indexOf: term from: 0 to: bytes size.
			index ifNotNil: [
					((reader at: #include) and: [ index + term size = bytes size ]) ifFalse: [ self error: 'early terminator' ].
					(term allSatisfy: [ :each | each = pad ]) ifTrue: [ ^ self ] ].
			(free > 0 and: [ (reader at: #include) not ]) ifTrue: [ ^ self ] ].
	(bytes isNotEmpty and: [ bytes last = pad ]) ifTrue: [ self error: 'value ends with padding' ]
]

{ #category : 'writing' }
KSWriter >> checkConstantInstances: layout of: struct [
	"Check supplied constants even if reading stopped before a required sequence field."

	layout do: [ :field |
			| name |
			name := field at: #name.
			((field includesKey: #constantValidation) and: [ struct ksAssigned: name ]) ifTrue: [
				struct ksDuring: field index: nil do: [ struct ksValidate: (field at: #rules) item: (struct at: name) ] ] ]
]

{ #category : 'writing' }
KSWriter >> checkRepeat: repeat values: value of: struct [

	value ifNil: [ self error: 'missing repetition' ].
	value size > 1000000 ifTrue: [ self error: 'too many elements' ].
	(repeat first = #count and: [ (struct ksEvaluate: repeat last item: nil) ~= value size ]) ifTrue: [
		self error: 'wrong repeat count' ].
	(repeat first = #until and: [ value isEmpty ]) ifTrue: [ self error: 'missing final element' ]
]

{ #category : 'writing' }
KSWriter >> child: child reader: reader of: struct on: buffer [

	| nested size inner |
	self check: child reader: reader of: struct.
	(reader includesKey: #size) ifFalse: [ ^ self write: child on: buffer ].
	size := self sizeOf: reader of: struct on: buffer.
	positioned ifTrue: [
			self
				stageSourceFor: child
				reader: reader
				of: struct
				on: buffer ].
	inner := ((reader includesKey: #process) or: [ (reader at: #term) isNotNil or: [ (reader at: #pad) isNotNil ] ]) ifFalse: [ size ].
	nested := self bufferFor: child size: inner.
	self write: child on: nested.
	(size isNil and: [ (reader at: #rest) not ]) ifTrue: [
			size := framing
				        reservedFor: struct
				        length: (nested lengthFor: child ksOriginalEnd)
				        reader: reader
				        on: buffer ].
	self
		defer: nested
		for: child
		on: buffer
		size: size
]

{ #category : 'writing' }
KSWriter >> compare: struct with: other [

	self rememberSourceFor: struct from: other.
	struct ksLayout do: [ :field |
			| name kind |
			name := field at: #name.
			kind := field at: #kind.
			(kind = #instance and: [ (struct ksDisabled: name) not and: [ (struct ksAssigned: name) not ] ]) ifTrue: [
				struct ksDuring: field index: nil do: [ self validateView: field in: other ] ].
			(kind = #sequence or: [ kind = #instance and: [ struct ksAssigned: name ] ]) ifTrue: [
					struct ksDuring: field index: nil do: [
							self
								compare: (struct at: name)
								with: (other at: name)
								field: field
								of: struct ] ] ]
]

{ #category : 'writing' }
KSWriter >> compare: a with: b field: field of: struct [

	a ifNil: [ (field includesKey: #contents) ifTrue: [ ^ self ] ].
	((field includesKey: #repeat) and: [ a isNotNil ]) ifFalse: [ ^ self compareValue: a with: b ].
	a size = b size ifFalse: [ self error: 'different count on reread' ].
	a withIndexDo: [ :each :index | struct ksDuring: field index: index - 1 do: [ self compareValue: each with: (b at: index) ] ]
]

{ #category : 'writing' }
KSWriter >> compareValue: a with: b [

	(a isKindOf: KSStruct) ifTrue: [
			a ksTypeName = b ksTypeName ifFalse: [ self error: 'different type on reread' ].
			^ self compare: a with: b ].
	a = b ifTrue: [ ^ self ].
	(a isFloat and: [ b isFloat ]) ifTrue: [
			(a isNaN and: [ b isNaN ]) ifTrue: [ ^ self ].
			(Float fromIEEE32Bit: a asIEEE32BitWord) = b ifTrue: [ ^ self ] ].
	self error: 'different value on reread'
]

{ #category : 'writing' }
KSWriter >> constructionSizeOf: struct [

	| owner field |
	owner := struct ksOwner.
	owner ifNil: [ ^ nil ].
	owner ksStream == struct ksStream ifTrue: [ ^ self constructionSizeOf: owner ].
	field := owner ksFieldNamed: struct ksOwnerField.
	^ owner ksDuring: field index: struct ksOwnerIndex do: [
			  | reader |
			  reader := owner ksSelected: (field at: #reader).
			  ((reader includesKey: #process) or: [ (reader at: #size ifAbsent: [ nil ]) isNil ]) ifTrue: [ ^ nil ].
			  ((reader at: #pad) isNotNil or: [ (reader at: #term) isNotNil ]) ifTrue: [ ^ nil ].
			  self class new
				  evaluate: (reader at: #size)
				  before: field
				  of: owner
				  child: struct ]
]

{ #category : 'writing' }
KSWriter >> copiesOf: bytes count: count on: buffer [
	"Budget the references and the objects that the verification read will create before allocating the collection."

	| cost |
	(count isInteger and: [ count between: 0 and: 1000000 ]) ifFalse: [ self error: 'invalid fixed contents count' ].
	cost := count * (bytes size + 32).
	cost > budget value ifTrue: [ self error: 'fixed contents allocation limit' ].
	budget value: budget value - cost.
	buffer check: buffer position + (count * bytes size).
	^ Array new: count withAll: bytes
]

{ #category : 'writing' }
KSWriter >> countView [

	viewCount := viewCount + 1.
	viewCount > 1000000 ifTrue: [ self error: 'too many positioned records' ]
]

{ #category : 'writing' }
KSWriter >> defer: nested for: child on: buffer size: size [
	"A later instance may target the child's stream. Only reserve space now when the encoded length is known."

	| start |
	start := buffer position.
	size ifNil: [ buffer position: start + (nested lengthFor: child ksOriginalEnd) ] ifNotNil: [ buffer skip: size ].
	buffer completeWith: [
			| end |
			end := self
				       finish: nested
				       for: child
				       on: buffer
				       at: start.
			(size isNil and: [ end isNotNil ]) ifTrue: [ buffer position: end ] ]
]

{ #category : 'writing' }
KSWriter >> duringWriteOf: struct on: buffer do: block [

	| layout |
	layout := struct ksLayout.
	((struct ksIsFresh or: [ buffer limit isNotNil ]) and: [ layout anySatisfy: [ :field | (field at: #kind) = #computed ] ])
		ifTrue: [
				struct ksClearComputed: layout.
				cleanup add: [ struct ksClearComputed: layout ] ].
	^ struct ksStream duringWrite: [ block value: layout ]
]

{ #category : 'writing' }
KSWriter >> enum: item reader: reader of: struct on: buffer [

	| enum value |
	enum := struct ksEnumeration: (reader at: #enum).
	value := KSOperators keyOf: item.
	(enum at: value) = item ifFalse: [ self error: 'wrong enumeration' ].
	self
		put: value
		reader: (struct ksSelected: (reader at: #base))
		of: struct
		on: buffer
]

{ #category : 'writing' }
KSWriter >> evaluate: expression before: field of: struct [
	"Constructor arguments may ask for the size of an earlier counted constant."

	^ self
		  evaluate: expression
		  before: field
		  of: struct
		  child: nil
]

{ #category : 'writing' }
KSWriter >> evaluate: expression before: field of: struct child: child [
	"Stage the prefix so a frame size can itself depend on its position."

	framing := KSWriteFraming new.
	^ self withBufferFor: struct size: (self constructionSizeOf: struct) do: [ :buffer |
			  self stageBefore: field of: struct on: buffer.
			  child ifNotNil: [
					  self
						  stageSiblingsBefore: child
						  of: struct
						  field: field
						  on: buffer ].
			  struct ksStream duringWrite: [
					  struct ksStream writingAtBit: buffer cursor.
					  struct ksDuring: field index: (child ifNotNil: [ child ksOwnerIndex ]) do: [ struct ksEvaluate: expression item: nil ] ] ]
]

{ #category : 'writing' }
KSWriter >> field: field of: struct on: buffer [

	| name condition |
	name := field at: #name.
	(struct ksDisabled: name) ifTrue: [ ^ self ].
	condition := field at: #condition.
	(condition isNotNil and: [ (struct ksEvaluate: condition item: nil) not ]) ifTrue: [ ^ self absent: field of: struct ].
	(field at: #kind) = #instance ifTrue: [ ^ self instance: field of: struct on: buffer ].
	self writeValue: field of: struct on: buffer
]

{ #category : 'writing' }
KSWriter >> field: field value: value of: struct on: buffer [

	| repeat |
	repeat := field at: #repeat ifAbsent: [
			          ^ self
				            item: value
				            field: field
				            of: struct
				            on: buffer ].
	self checkRepeat: repeat values: value of: struct.
	value withIndexDo: [ :each :index |
			struct ksDuring: field index: index - 1 do: [
					self
						item: each
						field: field
						of: struct
						on: buffer.
					(repeat first = #until and: [ (struct ksEvaluate: repeat last item: each) ~= (index = value size) ]) ifTrue: [
						self error: 'wrong repeat-until boundary' ] ] ].
	(repeat first = #end and: [ buffer remaining ifNil: [ false ] ifNotNil: [ :n | n ~= 0 ] ]) ifTrue: [
		self error: 'unused space after repeat' ]
]

{ #category : 'writing' }
KSWriter >> fill: remaining after: bytes reader: reader on: buffer [

	| pad term free |
	free := remaining.
	pad := reader at: #pad.
	term := reader at: #term.
	(pad isNil and: [ term isNil ]) ifTrue: [ self error: 'value shorter than size' ].
	term ifNotNil: [
			free := self
				        terminate: bytes
				        reader: reader
				        space: free
				        on: buffer ].
	pad ifNil: [ buffer skip: free ] ifNotNil: [ buffer bytes: (ByteArray new: free withAll: pad) ]
]

{ #category : 'writing' }
KSWriter >> finish: nested for: child on: buffer at: start [

	| owner |
	owner := child ksOwner.
	^ self duringWriteOf: owner on: buffer do: [ :layout |
			  | field |
			  field := layout detect: [ :each | (each at: #name) = child ksOwnerField ].
			  owner ksDuring: field index: child ksOwnerIndex do: [
					  (buffers at: owner ksStream) == buffer ifTrue: [ owner ksStream writingAtBit: 8 * start ].
					  buffer at: start do: [
							  self
								  frame: (nested finish: child ksOriginalEnd)
								  reader: (owner ksSelected: (field at: #reader))
								  of: owner
								  on: buffer.
							  framing check: [ buffer checkConflict ] of: owner at: field.
							  (field at: #kind) = #sequence ifTrue: [ buffer position ] ] ] ]
]

{ #category : 'writing' }
KSWriter >> fixed: bytes reader: reader size: size on: buffer [

	| free |
	buffer check: buffer position + size.
	free := size - bytes size.
	free < 0 ifTrue: [ self error: 'value exceeds size' ].


	(self
		 preserve: bytes
		 reader: reader
		 size: size
		 on: buffer) ifTrue: [ ^ self ].
	self checkBytes: bytes reader: reader space: free.
	buffer bytes: bytes.
	free = 0 ifTrue: [ ^ self ].
	self
		fill: free
		after: bytes
		reader: reader
		on: buffer
]

{ #category : 'writing' }
KSWriter >> followViews [
	"Visit siblings in declaration order. Retire a cycle marker after the whole branch."

	| stack |
	stack := views reversed asOrderedCollection.
	[ stack isEmpty ] whileFalse: [
			views := OrderedCollection new.
			stack removeLast value.
			views reverseDo: [ :next | stack add: next ] ]
]

{ #category : 'writing' }
KSWriter >> frame: bytes reader: reader of: struct on: buffer [

	| size raw |
	size := self sizeOf: reader of: struct on: buffer.
	raw := reader
		       at: #process
		       ifPresent: [ :name |
				       (size isNotNil and: [ (buffers at: struct ksStream) == buffer ]) ifTrue: [
					       struct ksStream writingAtBit: 8 * (buffer position + size) ].
				       self
					       inverse: bytes
					       reader: reader
					       of: struct
					       original:
					       (size
						        ifNil: [ (reader at: #rest) ifTrue: [ buffer original: buffer originalRemaining ] ]
						        ifNotNil: [ buffer original: size ]) ]
		       ifAbsent: [ bytes ].
	(size isNil and: [ (reader at: #rest) not ]) ifTrue: [
			^ self
				  terminated: raw
				  reader: reader
				  of: struct
				  on: buffer ].
	self
		fixed: raw
		reader: reader
		size: (size ifNil: [ raw size ])
		on: buffer
]

{ #category : 'writing' }
KSWriter >> instance: field of: struct on: buffer [

	| stream dest pos block wasPositioned |
	(self writesInstance: field of: struct) ifFalse: [ ^ self ].
	stream := struct ksDestinationFor: field.
	dest := buffers at: stream.
	pos := (field at: #position) ifNotNil: [ :expr | struct ksEvaluate: expr item: nil ].
	block := [
		         stream writingAtBit: dest cursor.
		         self writeValue: field of: struct on: dest ].
	wasPositioned := positioned.
	positioned := true.
	[ stream duringWrite: [ pos ifNil: [ block value ] ifNotNil: [ dest at: pos do: block ] ] ] ensure: [
		positioned := wasPositioned ]
]

{ #category : 'writing' }
KSWriter >> inverse: bytes reader: reader of: struct original: original [

	| args name |
	name := reader at: #process.
	args := (reader at: #keys) collect: [ :expr | struct ksEvaluate: expr item: nil ].
	(name = 'zlib' and: [ original isNotNil ]) ifTrue: [
			[
				(KSProcess zlib: original session: (KSReadSession new
						  maximumUnpackedSize: bytes size;
						  yourself)) = bytes ifTrue: [ ^ original ] ]
				on: KSReadError
				do: [ :ignored | ^ KSProcess inverse: bytes name: name arguments: args ] ].
	^ KSProcess inverse: bytes name: name arguments: args
]

{ #category : 'writing' }
KSWriter >> item: value field: field of: struct on: buffer [

	| reader item stream |
	stream := struct ksDestinationFor: field.
	stream writingAtBit: buffer cursor.
	reader := struct ksSelected: (field at: #reader).
	reader ifNil: [
			value ifNotNil: [ self error: 'unexpected switch value' ].
			^ self ].
	item := value ifNil: [ field at: #contents ifAbsent: [ self error: 'missing value' ] ].

	self
		put: item
		reader: reader
		of: struct
		on: buffer.
	stream writingAtBit: buffer cursor.
	framing
		check: [
				buffer checkConflict.
				struct ksValidate: (field at: #rules) item: item ]
		of: struct
		at: field
]

{ #category : 'writing' }
KSWriter >> preserve: bytes reader: reader size: size on: buffer [
	"Preserve unused bytes after a terminator if the visible value is unchanged."

	| original pad term |
	term := reader at: #term.
	pad := reader at: #pad.
	term ifNil: [ ^ false ].
	original := buffer original: size.
	original ifNil: [ ^ false ].
	(term allSatisfy: [ :each | each = pad ]) ifTrue: [ pad := nil ].
	((KSStream on: original)
		 readBytes: size
		 strip: pad
		 upTo: term
		 include: (reader at: #include)) = bytes ifFalse: [ ^ false ].
	buffer bytes: original.
	^ true
]

{ #category : 'writing' }
KSWriter >> put: item reader: reader of: struct on: buffer [

	| kind |
	kind := reader at: #kind.
	kind = #bits ifTrue: [ ^ self bits: item reader: reader on: buffer ].
	kind = #number ifTrue: [
			^ buffer
				  number: item
				  format: (reader at: #format)
				  width: (reader at: #width)
				  big: ((reader at: #big) ifNil: [ (reader at: #width) = 8 or: [ struct ksIsLittleEndian not ] ]) ].
	kind = #enum ifTrue: [
			^ self
				  enum: item
				  reader: reader
				  of: struct
				  on: buffer ].
	kind = #struct ifTrue: [
			^ self
				  child: item
				  reader: reader
				  of: struct
				  on: buffer ].
	self
		frame: (self bytes: item reader: reader)
		reader: reader
		of: struct
		on: buffer
]

{ #category : 'writing' }
KSWriter >> queueView: value [
	"Use an explicit stack so a long chain of offsets does not consume the call stack."

	(value isKindOf: KSStruct) ifFalse: [ ^ self ].
	views add: [ self visitView: value ]
]

{ #category : 'writing' }
KSWriter >> rejectRead: error at: field [

	| location name |
	location := field at: #location.
	(error struct isNotNil and: [ error path isNotEmpty ]) ifTrue: [
			name := (error path findTokens: '.') last copyUpTo: $[.
			(error struct includesField: name) ifTrue: [ location := (error struct ksFieldNamed: name) at: #location ] ].
	KSConsistencyError new
		path: error path location: location reason: error description;
		signal
]

{ #category : 'writing' }
KSWriter >> rememberSourceFor: struct from: other [

	stagedSources ifEmpty: [ ^ self ].
	(stagedSources includesKey: struct) ifTrue: [ stagedSources at: struct put: other ].
	struct ksInstanceNames ifNotEmpty: [ cleanup add: [ framing committed ifTrue: [ struct ksClearUnassigned ] ] ]
]

{ #category : 'writing' }
KSWriter >> sameContext: active as: candidate [
	"Match the parent chain actually followed by expressions on this path."

	| session earlier current |
	session := active ksStream session.
	earlier := active.
	current := candidate.
	session parentDepth timesRepeat: [
			earlier := earlier ksContextParent.
			current := current ksContextParent.
			earlier == current ifTrue: [ ^ true ].
			(earlier isNil or: [ current isNil ]) ifTrue: [ ^ false ].
			earlier ksStream bytes == current ksStream bytes ifFalse: [ ^ false ].
			(self viewKey: earlier) = (self viewKey: current) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'writing' }
KSWriter >> sizeOf: reader of: struct on: buffer [

	| size |
	size := (reader at: #rest)
		        ifTrue: [ buffer remaining ]
		        ifFalse: [ (reader at: #size) ifNotNil: [ :expr | struct ksEvaluate: expr item: nil ] ].
	size ifNotNil: [
			(size isInteger and: [ size >= 0 ]) ifFalse: [ self error: 'invalid size' ].
			buffer check: buffer position + size ].
	^ size
]

{ #category : 'writing' }
KSWriter >> stage: temporary default: final for: name of: struct [
	"Publish the active default only after verification. An unsuccessful pass restores the previous field."

	| previous |
	previous := (struct ksHasRead: name) ifTrue: [ struct at: name ].
	struct ksSet: name to: temporary.
	cleanup add: [
			struct ksSet: name to: (framing committed
					 ifTrue: [
							 struct ksMarkDefault: name.
							 final ]
					 ifFalse: [ previous ]) ]
]

{ #category : 'writing' }
KSWriter >> stageBefore: field of: struct on: buffer [
	"An unsized record starts after its enclosing prefix on the same stream."

	| owner |
	owner := struct ksOwner.
	(owner isNotNil and: [ owner ksStream == struct ksStream ]) ifTrue: [
			| enclosing |
			enclosing := owner ksFieldNamed: struct ksOwnerField.
			self stageBefore: enclosing of: owner on: buffer.
			self
				stageSiblingsBefore: struct
				of: owner
				field: enclosing
				on: buffer ].
	self duringWriteOf: struct on: buffer do: [ :layout |
			| prefix |
			prefix := layout copyUpTo: (layout detect: [ :each | (each at: #name) = (field at: #name) ]).
			self writeFields: prefix of: struct on: buffer.
			struct ksStream writingAtBit: buffer cursor.
			field at: #position ifPresent: [ :position | position ifNotNil: [ buffer position: (struct ksEvaluate: position item: nil) ] ] ]
]

{ #category : 'writing' }
KSWriter >> stageSiblingsBefore: struct of: owner field: field on: buffer [

	| siblings |
	(struct ksOwnerIndex ifNil: [ 0 ]) = 0 ifTrue: [ ^ self ].
	siblings := owner ksElementsFor: struct ksOwnerField.
	owner ksStream duringWrite: [
			1 to: struct ksOwnerIndex do: [ :i |
					owner ksDuring: field index: i - 1 do: [
							self
								item: (siblings at: i)
								field: field
								of: owner
								on: buffer ] ] ]
]

{ #category : 'writing' }
KSWriter >> stageSourceFor: child reader: reader of: struct on: buffer [
	"Resolve the slice at the destination cursor, after preceding elements and edits to offsets."

	| stream source slice |
	stream := struct ksDestinationFor: (struct ksFieldNamed: child ksOwnerField).
	source := stream copy.
	source writingSize: nil.
	source position: buffer position.
	slice := stream duringWrite: [
			         stream writingAtBit: buffer position * 8.
			         struct ksSlice: source reader: reader stream: stream ].
	stagedSources at: child put: nil.
	child ksStageSource: slice cleanup: cleanup
]

{ #category : 'writing' }
KSWriter >> supply: field of: struct on: buffer [

	| name repeat value constant |
	name := field at: #name.
	constant := (struct ksHasRead: name) ifTrue: [ struct at: name ].
	(constant isNotNil and: [ (constant isKindOf: KSRepeatedContents) not ]) ifTrue: [ ^ self ].
	repeat := field at: #repeat ifAbsent: [ nil ].
	constant ifNil: [ constant := struct ksConstantFor: field ].
	value := repeat ifNil: [ constant ] ifNotNil: [
			         | items |
			         repeat first = #count ifFalse: [ ^ self ].
			         items := self copiesOf: (field at: #contents) count: (struct ksEvaluate: repeat last item: nil) on: buffer.
			         framing remember: constant size: items size.
			         items ].
	self
		stage: value
		default: constant
		for: name
		of: struct
]

{ #category : 'writing' }
KSWriter >> terminate: bytes reader: reader space: free on: buffer [

	| term |
	term := reader at: #term.
	(reader at: #include) ifTrue: [
			((bytes endsWith: term) or: [ (reader at: #pad) isNotNil and: [ (term allSatisfy: [ :each | each = (reader at: #pad) ]) not ] ])
				ifFalse: [ self error: 'missing included terminator' ].
			^ free ].
	free < term size ifTrue: [ self error: 'no space for terminator' ].
	buffer bytes: term.
	^ free - term size
]

{ #category : 'writing' }
KSWriter >> terminated: bytes reader: reader of: struct on: buffer [

	| term omit |
	term := reader at: #term.
	omit := framing
		        canEndWithoutTerminator: reader
		        bytes: bytes
		        of: struct
		        on: buffer.
	(framing
		 fits: struct
		 length: bytes size
		 reader: reader
		 omit: omit) ifFalse: [ ^ self ].
	buffer bytes: bytes.
	omit ifTrue: [ ^ self ].
	(reader at: #include)
		ifTrue: [ (bytes endsWith: term) ifFalse: [ self error: 'missing included terminator' ] ]
		ifFalse: [ buffer bytes: term ].
	(reader at: #consume) ifFalse: [ buffer position: buffer position - term size ]
]

{ #category : 'writing' }
KSWriter >> validateChildrenOf: value [

	(value isKindOf: KSStruct) ifFalse: [ ^ self ].
	depth := depth + 1.
	depth > (value ksStream session maximumDepth min: 256) ifTrue: [ self error: 'verification nesting limit' ].
	value ksLayout do: [ :field |
			| name |
			name := field at: #name.
			(field at: #kind) = #instance ifTrue: [ value ksDuring: field index: nil do: [ self validateView: field in: value ] ].
			(field at: #kind) = #sequence ifTrue: [
					| child |
					child := value at: name.
					(field includesKey: #repeat)
						ifTrue: [ child ifNotNil: [ child do: [ :each | self validateChildrenOf: each ] ] ]
						ifFalse: [ self validateChildrenOf: child ] ] ].
	depth := depth - 1
]

{ #category : 'writing' }
KSWriter >> validateView: field in: other [

	| value |
	value := [ other at: (field at: #name) ]
		         on: KSReadError
		         do: [ :error | self rejectRead: error at: field ].
	(field includesKey: #repeat)
		ifTrue: [ value ifNotNil: [ value do: [ :each | self queueView: each ] ] ]
		ifFalse: [ self queueView: value ]
]

{ #category : 'writing' }
KSWriter >> verify: root bytes: bytes [

	| other limits session |
	limits := root ksStream session.
	session := KSReadSession new
		           trackParents;
		           maximumDepth: limits maximumDepth;
		           maximumEmptyElements: limits maximumEmptyElements;
		           maximumUnpackedSize: (limits maximumUnpackedSize min: 67108864);
		           yourself.
	other := root ksIdentity newStruct.
	other ksArguments: root ksParameters.
	[ other ksReadFrom: (root ksInput: bytes session: session) ]
		on: KSReadError
		do: [ :error |
				KSConsistencyError new
					path: error path location: root ksTypeName reason: error description;
					signal ].
	viewCount := 0.
	views := OrderedCollection new.
	visited := IdentityDictionary new.
	self compare: root with: other.
	self followViews
]

{ #category : 'writing' }
KSWriter >> viewKey: value [
	"Identify the same record reached again on one path."

	| stream |
	stream := value ksStream.
	^ {
		  value ksIdentity.
		  (stream offset - stream position).
		  stream size.
		  value ksOriginalStart.
		  value ksOriginalEnd.
		  value ksParameters.
		  value ksByteOrder.
		  value ksRoot.
		  value ksOwnerIndex }
]

{ #category : 'writing' }
KSWriter >> visitView: value [
	"Only a matching active context closes a cycle. Reuse completed views while the reread has never consulted a parent."

	| seen key active session |
	session := value ksStream session.
	seen := visited at: value ksStream bytes ifAbsentPut: [ Dictionary new ].
	key := self viewKey: value.
	active := seen at: key ifAbsent: [ nil ].
	active ifNotNil: [
		(session parentDepth = 0 or: [ active anySatisfy: [ :each | self sameContext: each as: value ] ]) ifTrue: [ ^ self ] ].
	self countView.
	active ifNil: [
			active := OrderedCollection new.
			seen at: key put: active ].
	active add: value.
	self validateChildrenOf: value.
	views add: [ active removeLast ]
]

{ #category : 'writing' }
KSWriter >> withBufferFor: root size: length do: block [

	| buffer |
	depth := 0.
	positioned := false.
	framing beginPass.
	budget := 67108864 asValueHolder.
	buffers := IdentityDictionary new.
	stagedSources := IdentityDictionary new.
	cleanup := OrderedCollection new.
	^ [
		  buffer := self bufferFor: root size: length.
		  buffer startAtBit: root ksOriginalStart low: root ksStartLow.
		  block value: buffer ] ensure: [
			  cleanup reverseDo: [ :each | each value ].
			  cleanup := nil ]
]

{ #category : 'writing' }
KSWriter >> write: struct on: buffer [

	depth := depth + 1.
	depth > (struct ksStream session maximumDepth min: 256) ifTrue: [ self error: 'write nesting limit' ].
	[ self duringWriteOf: struct on: buffer do: [ :layout | self writeFields: layout of: struct on: buffer ] ] ensure: [
		depth := depth - 1 ]
]

{ #category : 'writing' }
KSWriter >> writeFields: layout of: struct on: buffer [

	struct ksStream writingAtBit: buffer cursor.
	struct ksChooseEndian.
	self checkConstantInstances: layout of: struct.
	layout do: [ :field |
			(#( sequence instance ) includes: (field at: #kind)) ifTrue: [
					struct ksStream writingAtBit: buffer cursor.
					framing stage: [ struct ksDuring: field index: nil do: [ self field: field of: struct on: buffer ] ] ] ]
]

{ #category : 'writing' }
KSWriter >> writeValue: field of: struct on: buffer [

	(field includesKey: #contents) ifTrue: [ self supply: field of: struct on: buffer ].
	self
		field: field
		value: (struct at: (field at: #name))
		of: struct
		on: buffer
]

{ #category : 'writing' }
KSWriter >> writesInstance: field of: struct [

	(struct ksAssigned: (field at: #name)) ifTrue: [ ^ true ].
	struct ksIsFresh ifFalse: [ ^ false ].
	(field includesKey: #contents) ifFalse: [ self error: 'missing parse instance' ].
	^ true
]
