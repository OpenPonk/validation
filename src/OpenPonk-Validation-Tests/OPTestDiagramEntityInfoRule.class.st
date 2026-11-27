"
Concrete verification-category diagram test rule reporting an informational diagnostic for test entities named InfoEntity.
"
Class {
	#name : 'OPTestDiagramEntityInfoRule',
	#superclass : 'OPTestDiagramValidationRule',
	#category : 'OpenPonk-Validation-Tests-Validation',
	#package : 'OpenPonk-Validation-Tests',
	#tag : 'Validation'
}

{ #category : 'accessing' }
OPTestDiagramEntityInfoRule class >> ruleCategory [

	^ #verification
]

{ #category : 'accessing' }
OPTestDiagramEntityInfoRule class >> targetClass [

	^ OPTestEntityModel
]

{ #category : 'validating' }
OPTestDiagramEntityInfoRule >> validateObject: anEntity inModel: aModelContext [

	anEntity name = 'InfoEntity' ifFalse: [ ^ #(  ) ].
	^ { (self infoFor: anEntity text: 'Entity has informational note') }
]
