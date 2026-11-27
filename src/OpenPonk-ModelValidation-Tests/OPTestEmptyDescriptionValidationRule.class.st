"
Test validation rule fixture returning an empty description to verify default settings fallback text.
"
Class {
	#name : 'OPTestEmptyDescriptionValidationRule',
	#superclass : 'OPValidationRule',
	#category : 'OpenPonk-ModelValidation-Tests-Settings',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Settings'
}

{ #category : 'accessing' }
OPTestEmptyDescriptionValidationRule class >> ruleDescription [

	^ ''
]

{ #category : 'validating' }
OPTestEmptyDescriptionValidationRule >> validateObject: anObject inModel: aModelContext [

	^ #(  )
]
