"
Abstract test validation rule targeting OpenPonk test diagram models for integration tests in the UI validation package.
"
Class {
	#name : 'OPTestDiagramValidationRule',
	#superclass : 'OPValidationRule',
	#category : 'OpenPonk-Validation-Tests-Validation',
	#package : 'OpenPonk-Validation-Tests',
	#tag : 'Validation'
}

{ #category : 'testing' }
OPTestDiagramValidationRule class >> isAbstract [

	^ self == OPTestDiagramValidationRule
]
