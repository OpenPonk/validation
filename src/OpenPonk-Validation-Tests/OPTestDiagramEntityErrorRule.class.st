"
Concrete verification-category diagram test rule reporting an error for test entities named ErrorEntity.
"
Class {
	#name : 'OPTestDiagramEntityErrorRule',
	#superclass : 'OPTestDiagramValidationRule',
	#category : 'OpenPonk-Validation-Tests-Validation',
	#package : 'OpenPonk-Validation-Tests',
	#tag : 'Validation'
}

{ #category : 'accessing' }
OPTestDiagramEntityErrorRule class >> ruleCategory [

	^ #verification
]

{ #category : 'accessing' }
OPTestDiagramEntityErrorRule class >> ruleName [

	^ 'Entity name must not be ErrorEntity'
]

{ #category : 'accessing' }
OPTestDiagramEntityErrorRule class >> targetClass [

	^ OPTestEntityModel
]

{ #category : 'validating' }
OPTestDiagramEntityErrorRule >> validateObject: anEntity inModel: aModelContext [

	anEntity name = 'ErrorEntity' ifFalse: [ ^ #(  ) ].
	^ { (self errorFor: anEntity text: 'Entity has forbidden error name') }
]
