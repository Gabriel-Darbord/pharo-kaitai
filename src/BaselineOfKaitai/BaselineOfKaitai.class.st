"
I say what to load.

- `Runtime`: what classes made by the generator need.
- `Core`: the default. It loads descriptions, reads files with them, makes classes, and shows files in the inspector.
- `Tests`: Core and the tests of the project.
- `Official`: Core and the tests made from those of Kaitai Struct. They need the files that `scripts/fetch-references.sh` gets.
- `Files`: Core and the comparison with the official compiler on real files. It needs what `scripts/fetch-real-files.sh` gets.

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
				baseline: 'Encoding' with: [
						spec
							repository: 'github://Gabriel-Darbord/pharo-encoding:fdbc957fda977d66a0c69a19b43cd6d5d276a2cb/src';
							loads: #( 'Core' ) ];
				package: 'Kaitai-Runtime' with: [ spec requires: #( 'Encoding' ) ];
				package: 'Kaitai-Core' with: [ spec requires: #( 'Kaitai-Runtime' ) ];
				package: 'Kaitai-Generator' with: [ spec requires: #( 'Kaitai-Core' ) ];
				package: 'Kaitai-Inspector' with: [ spec requires: #( 'Kaitai-Core' ) ];
				package: 'Kaitai-Conformance' with: [ spec requires: #( 'Kaitai-Generator' ) ];
				package: 'Kaitai-Tests' with: [ spec requires: #( 'Kaitai-Generator' 'Kaitai-Inspector' 'Kaitai-Conformance' ) ];
				package: 'Kaitai-Tests-Official' with: [ spec requires: #( 'Kaitai-Conformance' ) ];
				package: 'Kaitai-Tests-Files' with: [ spec requires: #( 'Kaitai-Conformance' 'Kaitai-Tests-Official' ) ].
			spec
				group: 'Runtime' with: #( 'Kaitai-Runtime' );
				group: 'Core' with: #( 'Kaitai-Core' 'Kaitai-Generator' 'Kaitai-Inspector' );
				group: 'Tests' with: #( 'Core' 'Kaitai-Tests' );
				group: 'Official' with: #( 'Core' 'Kaitai-Tests-Official' );
				group: 'Files' with: #( 'Core' 'Kaitai-Tests-Files' );
				group: 'default' with: #( 'Core' ) ]
]
