"
Concrete test validator operating on OpenPonk test container models for diagram session and GUI tests.
"
Class {
	#name : 'OPTestDiagramModelValidator',
	#superclass : 'OPModelValidator',
	#instVars : [
		'customTitle',
		'customDocumentationUrl'
	],
	#category : 'OpenPonk-Validation-Tests-Validation',
	#package : 'OpenPonk-Validation-Tests',
	#tag : 'Validation'
}

{ #category : 'accessing' }
OPTestDiagramModelValidator >> documentationUrl [

	^ customDocumentationUrl ifNil: [ super documentationUrl ]
]

{ #category : 'accessing' }
OPTestDiagramModelValidator >> documentationUrl: aString [

	customDocumentationUrl := aString
]

{ #category : 'accessing' }
OPTestDiagramModelValidator >> ruleBaseClass [

	^ OPTestDiagramValidationRule
]

{ #category : 'accessing' }
OPTestDiagramModelValidator >> title [

	^ customTitle ifNil: [ super title ]
]

{ #category : 'accessing' }
OPTestDiagramModelValidator >> title: aString [

	customTitle := aString
]

{ #category : 'accessing' }
OPTestDiagramModelValidator >> validatedObjectsIn: aModel [

	^ aModel entities
]
