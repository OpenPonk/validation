"
Lightweight domain element fixture used to test headless validation rules without depending on OpenPonk core packages.
"
Class {
	#name : 'OPTestValidationElement',
	#superclass : 'Object',
	#instVars : [
		'name',
		'isValid'
	],
	#category : 'OpenPonk-ModelValidation-Tests-Rules',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Rules'
}

{ #category : 'initialization' }
OPTestValidationElement >> initialize [

	super initialize.
	name := 'Element'.
	isValid := true
]

{ #category : 'accessing' }
OPTestValidationElement >> isValid [

	^ isValid
]

{ #category : 'accessing' }
OPTestValidationElement >> isValid: aBoolean [

	isValid := aBoolean
]

{ #category : 'accessing' }
OPTestValidationElement >> name [

	^ name
]

{ #category : 'accessing' }
OPTestValidationElement >> name: aString [

	name := aString
]

{ #category : 'printing' }
OPTestValidationElement >> printOn: aStream [

	aStream << name
]
