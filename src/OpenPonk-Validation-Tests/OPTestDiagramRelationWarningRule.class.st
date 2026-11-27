"
Concrete antipattern-category diagram test rule reporting a warning with documentation URL for test relations.
"
Class {
	#name : 'OPTestDiagramRelationWarningRule',
	#superclass : 'OPTestDiagramValidationRule',
	#category : 'OpenPonk-Validation-Tests-Validation',
	#package : 'OpenPonk-Validation-Tests',
	#tag : 'Validation'
}

{ #category : 'accessing' }
OPTestDiagramRelationWarningRule class >> documentationUrl [

	^ 'https://example.org/relation-warning'
]

{ #category : 'accessing' }
OPTestDiagramRelationWarningRule class >> ruleCategory [

	^ #antipattern
]

{ #category : 'accessing' }
OPTestDiagramRelationWarningRule class >> targetClass [

	^ OPTestRelationModel
]

{ #category : 'validating' }
OPTestDiagramRelationWarningRule >> validateObject: aRelation inModel: aModelContext [

	^ { (self warningFor: aRelation text: 'Relation triggers warning') }
]
