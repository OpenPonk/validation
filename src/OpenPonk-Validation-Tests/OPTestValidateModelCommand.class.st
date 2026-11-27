"
Concrete test validation command used to verify OPValidateModelCommand execution under Commander.
"
Class {
	#name : 'OPTestValidateModelCommand',
	#superclass : 'OPValidateModelCommand',
	#instVars : [
		'customValidator'
	],
	#category : 'OpenPonk-Validation-Tests-Commands',
	#package : 'OpenPonk-Validation-Tests',
	#tag : 'Commands'
}

{ #category : 'accessing' }
OPTestValidateModelCommand >> validator [

	^ customValidator ifNil: [ OPTestDiagramModelValidator new ]
]

{ #category : 'accessing' }
OPTestValidateModelCommand >> validator: aValidator [

	customValidator := aValidator
]
