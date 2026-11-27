"
Metacello baseline for the OpenPonk validation framework. Defines the headless model validation engine group ('model'), the UI and diagram integration plugin group ('plugin'), and the standalone build group ('default').
"
Class {
	#name : 'BaselineOfOpenPonkValidation',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfOpenPonkValidation',
	#package : 'BaselineOfOpenPonkValidation'
}

{ #category : 'baselines' }
BaselineOfOpenPonkValidation >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec baseline: 'OpenPonk' with: [ spec repository: 'github://OpenPonk/openponk' ].
			spec
				package: 'OpenPonk-ModelValidation';
				package: 'OpenPonk-ModelValidation-Tests' with: [ spec requires: #( 'OpenPonk-ModelValidation' ) ];
				package: 'OpenPonk-Validation' with: [ spec requires: #( 'OpenPonk-ModelValidation' ) ];
				package: 'OpenPonk-Validation-Tests' with: [ spec requires: #( 'OpenPonk-Validation' ) ].
			spec
				group: 'model' with: #( 'OpenPonk-ModelValidation' 'OpenPonk-ModelValidation-Tests' );
				group: 'plugin' with: #( 'model' 'OpenPonk-Validation' 'OpenPonk-Validation-Tests' );
				group: 'default' with: #( 'OpenPonk' 'plugin' ) ]
]
