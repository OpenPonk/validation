"
Concrete verification-category test rule that reports an error when a fixture element is marked invalid.
"
Class {
	#name : 'OPTestErrorValidationRule',
	#superclass : 'OPTestValidationRule',
	#category : 'OpenPonk-ModelValidation-Tests-Rules',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPTestErrorValidationRule class >> ruleCategory [

	^ #verification
]

{ #category : 'accessing' }
OPTestErrorValidationRule class >> ruleName [

	^ 'Element validity'
]

{ #category : 'accessing' }
OPTestErrorValidationRule class >> targetClass [

	^ OPTestValidationElement
]

{ #category : 'validating' }
OPTestErrorValidationRule >> validateObject: anElement inModel: aModelContext [

	anElement isValid ifTrue: [ ^ #(  ) ].
	^ { (self errorFor: anElement text: anElement name , ' is invalid') }
]
