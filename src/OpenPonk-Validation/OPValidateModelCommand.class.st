"
Abstract Commander 1 model command that runs a notation model validator and opens or updates the managed validation results window for the active diagram controller.
"
Class {
	#name : 'OPValidateModelCommand',
	#superclass : 'OPModelCommand',
	#category : 'OpenPonk-Validation-Commands',
	#package : 'OpenPonk-Validation',
	#tag : 'Commands'
}

{ #category : 'testing' }
OPValidateModelCommand class >> isAbstract [

	^ self == OPValidateModelCommand
]

{ #category : 'accessing' }
OPValidateModelCommand >> defaultMenuItemName [

	^ 'Validate model'
]

{ #category : 'execution' }
OPValidateModelCommand >> execute [

	^ OPValidationResultsGUI openForDiagramController: self diagramController validator: self validator
]

{ #category : 'accessing' }
OPValidateModelCommand >> validator [

	self subclassResponsibility
]
