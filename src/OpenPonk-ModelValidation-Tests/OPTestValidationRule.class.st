"
Abstract test rule base class used to verify hierarchy-based rule discovery and validation execution in headless tests.
"
Class {
	#name : 'OPTestValidationRule',
	#superclass : 'OPValidationRule',
	#category : 'OpenPonk-ModelValidation-Tests-Rules',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Rules'
}

{ #category : 'testing' }
OPTestValidationRule class >> isAbstract [

	^ self == OPTestValidationRule
]
