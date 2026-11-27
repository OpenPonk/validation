"
Concrete test validator targeting the test validation rule hierarchy and fixture domain model.
"
Class {
	#name : 'OPTestModelValidator',
	#superclass : 'OPModelValidator',
	#instVars : [
		'validatesRoot',
		'customContext'
	],
	#category : 'OpenPonk-ModelValidation-Tests-Validators',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Validators'
}

{ #category : 'accessing' }
OPTestModelValidator >> customContext: anObject [

	customContext := anObject
]

{ #category : 'accessing' }
OPTestModelValidator >> documentationUrl [

	^ 'https://example.org/validation-docs'
]

{ #category : 'initialization' }
OPTestModelValidator >> initialize [

	super initialize.
	validatesRoot := true
]

{ #category : 'accessing' }
OPTestModelValidator >> modelContextFor: aModel [

	^ customContext ifNil: [ super modelContextFor: aModel ]
]

{ #category : 'accessing' }
OPTestModelValidator >> ruleBaseClass [

	^ OPTestValidationRule
]

{ #category : 'accessing' }
OPTestModelValidator >> title [

	^ 'Test Model Validation'
]

{ #category : 'accessing' }
OPTestModelValidator >> validatedObjectsIn: aModel [

	^ aModel elements
]

{ #category : 'accessing' }
OPTestModelValidator >> validatesModelRoot [

	^ validatesRoot
]

{ #category : 'accessing' }
OPTestModelValidator >> validatesModelRoot: aBoolean [

	validatesRoot := aBoolean
]
