"
I make Pharo classes from a description, for a program that ships: it then needs the package Kaitai-Runtime only, and reads faster than the interpreter.

```smalltalk
| generator |
generator := KSClassGenerator new
	packageName: 'MyProgram-Formats';
	prefix: 'My';
	yourself.
(generator generate: (KSDescription fromFile: 'png.ksy')) fromFile: 'logo.png'
```

Every type becomes a subclass of KSGeneratedStruct, also the types in imported files. A field becomes a slot and an accessor in camel case: `len_data` is `lenData`. Where the name already means something in Pharo, `Field` stands behind it, as in `classField`.

To generate again replaces all methods I made. Put your own methods for these classes in extension protocols of your package: I keep those.
"
Class {
	#name : 'KSClassGenerator',
	#superclass : 'Object',
	#instVars : [
		'packageName',
		'prefix',
		'types'
	],
	#category : 'Kaitai-Generator',
	#package : 'Kaitai-Generator'
}

{ #category : 'accessing' }
KSClassGenerator >> classes [
	"Answer the classes I made last, the top-level one first."

	^ types values collect: [ :each | self environment at: each className asSymbol ]
]

{ #category : 'private' }
KSClassGenerator >> compile: associations in: aClass [
	"Compile what changed, and remove the methods that are not made any more. Extensions of other packages stay."

	| made |
	made := associations collect: [ :each |
			        | selector |
			        selector := (OCParser parseMethod: each value) selector.
			        (aClass sourceCodeAt: selector ifAbsent: [ nil ]) = each value ifFalse: [
				        aClass compile: each value classified: each key ].
			        selector ].
	aClass methods do: [ :each |
		(each isExtension or: [ made includes: each selector ]) ifFalse: [ aClass removeSelector: each selector ] ]
]

{ #category : 'private' }
KSClassGenerator >> compileMethodsOf: aGeneratedType [

	| class |
	class := self environment at: aGeneratedType className asSymbol.
	aGeneratedType writeMethods.
	self compile: aGeneratedType methods in: class.
	self compile: aGeneratedType classMethods in: class class.
	class ksForgetFields
]

{ #category : 'private' }
KSClassGenerator >> defineClassOf: aGeneratedType [

	| name class |
	name := aGeneratedType className asSymbol.
	self environment at: name ifPresent: [ :existing |
			((existing isKindOf: Class) and: [ (existing inheritsFrom: KSGeneratedStruct) and: [ existing package name = packageName ] ])
				ifFalse: [ ^ KSError signal: ('The name {1} is taken in this image. Choose a prefix for the classes.' format: { name }) ] ].
	class := (KSGeneratedStruct << name)
		         slots: (aGeneratedType slotNames collect: [ :each | each asSymbol ]);
		         package: packageName;
		         install.
	class comment: aGeneratedType comment
]

{ #category : 'accessing' }
KSClassGenerator >> environment [

	^ self class environment
]

{ #category : 'generating' }
KSClassGenerator >> generate: aDescription [
	"Make the classes, or make them again, and answer the one for the top-level type."

	| specs |
	specs := aDescription type allSpecs asOrderedCollection.
	specs remove: aDescription type.
	specs addFirst: aDescription type.
	types := OrderedDictionary new.
	specs do: [ :each | types at: each put: (KSGeneratedType spec: each className: (self newClassNameFor: each) generator: self) ].
	types do: [ :each | self defineClassOf: each ].
	types do: [ :each | self compileMethodsOf: each ].
	^ self environment at: (self typeFor: aDescription type) className asSymbol
]

{ #category : 'initialization' }
KSClassGenerator >> initialize [

	super initialize.
	packageName := 'Kaitai-Generated'.
	prefix := ''
]

{ #category : 'private' }
KSClassGenerator >> newClassNameFor: aTypeSpec [
	"Answer `PngIhdrChunk` for the type `ihdr_chunk` of `png`, with a number when another type has this name already."

	| base name count |
	base := String streamContents: [ :out |
			        out << prefix.
			        aTypeSpec names do: [ :type | (type substrings: '_') do: [ :each | out << each capitalized ] ] ].
	name := base.
	count := 1.
	[ types values anySatisfy: [ :each | each className = name ] ] whileTrue: [
			count := count + 1.
			name := base , count printString ].
	^ name
]

{ #category : 'accessing' }
KSClassGenerator >> packageName [

	^ packageName
]

{ #category : 'accessing' }
KSClassGenerator >> packageName: aString [
	"Take the name of the package for the classes. It is made when it is not there."

	packageName := aString
]

{ #category : 'accessing' }
KSClassGenerator >> prefix [

	^ prefix
]

{ #category : 'accessing' }
KSClassGenerator >> prefix: aString [
	"Take the start of every class name."

	prefix := aString
]

{ #category : 'accessing' }
KSClassGenerator >> typeFor: aTypeSpec [
	"Answer the KSGeneratedType for a type of the description."

	^ types at: aTypeSpec
]
