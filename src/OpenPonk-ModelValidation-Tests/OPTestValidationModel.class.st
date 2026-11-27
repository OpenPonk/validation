"
Lightweight domain root model fixture used to test headless model validation without depending on OpenPonk core packages.
"
Class {
	#name : 'OPTestValidationModel',
	#superclass : 'Object',
	#instVars : [
		'name',
		'elements'
	],
	#category : 'OpenPonk-ModelValidation-Tests-Rules',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPTestValidationModel >> addElement: anElement [

	elements add: anElement.
	^ anElement
]

{ #category : 'accessing' }
OPTestValidationModel >> elements [

	^ elements
]

{ #category : 'initialization' }
OPTestValidationModel >> initialize [

	super initialize.
	name := 'TestModel'.
	elements := OrderedCollection new
]

{ #category : 'accessing' }
OPTestValidationModel >> name [

	^ name
]

{ #category : 'accessing' }
OPTestValidationModel >> name: aString [

	name := aString
]
