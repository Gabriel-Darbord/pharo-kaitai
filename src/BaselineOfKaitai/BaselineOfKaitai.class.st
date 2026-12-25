"
I say what to load.

- `Runtime`: what classes made by the generator need.
- `Core`: the default. It loads descriptions, reads files with them, makes classes, and shows files in the inspector.
- `Tests`: Core and the tests of the project.
- `Official`: Core and the tests made from those of Kaitai Struct. They need the files that `scripts/fetch-references.sh` gets.

```smalltalk
Metacello new
	baseline: 'Kaitai';
	repository: 'github://Gabriel-Darbord/pharo-kaitai:main/src';
	load
```
"
Class {
	#name : 'BaselineOfKaitai',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfKaitai',
	#package : 'BaselineOfKaitai'
}

{ #category : 'baselines' }
BaselineOfKaitai >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'Kaitai-Runtime';
				package: 'Kaitai-Core' with: [ spec requires: #( 'Kaitai-Runtime' ) ];
				package: 'Kaitai-Generator' with: [ spec requires: #( 'Kaitai-Core' ) ];
				package: 'Kaitai-Inspector' with: [ spec requires: #( 'Kaitai-Core' ) ];
				package: 'Kaitai-Conformance' with: [ spec requires: #( 'Kaitai-Generator' ) ];
				package: 'Kaitai-Tests' with: [ spec requires: #( 'Kaitai-Generator' 'Kaitai-Inspector' 'Kaitai-Conformance' ) ];
				package: 'Kaitai-Tests-Official' with: [ spec requires: #( 'Kaitai-Conformance' ) ].
			spec
				group: 'Runtime' with: #( 'Kaitai-Runtime' );
				group: 'Core' with: #( 'Kaitai-Core' 'Kaitai-Generator' 'Kaitai-Inspector' );
				group: 'Tests' with: #( 'Core' 'Kaitai-Tests' );
				group: 'Official' with: #( 'Core' 'Kaitai-Tests-Official' );
				group: 'default' with: #( 'Core' ) ]
]
