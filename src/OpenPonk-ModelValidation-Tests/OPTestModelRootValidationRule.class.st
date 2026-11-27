"
Concrete model-level test rule targeting the fixture root model and reporting an info message when it has no elements.
"
Class {
	#name : 'OPTestModelRootValidationRule',
	#superclass : 'OPTestValidationRule',
	#category : 'OpenPonk-ModelValidation-Tests-Rules',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPTestModelRootValidationRule class >> ruleCategory [

	^ #verification
]

{ #category : 'accessing' }
OPTestModelRootValidationRule class >> targetClass [

	^ OPTestValidationModel
]

{ #category : 'validating' }
OPTestModelRootValidationRule >> validateObject: aModel inModel: aModelContext [

	aModel elements isNotEmpty ifTrue: [ ^ #(  ) ].
	^ { (self infoFor: aModel text: 'Model contains no elements') }
]
