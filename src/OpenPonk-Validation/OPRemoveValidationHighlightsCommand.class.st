"
Abstract Commander 1 model command that clears transient validation highlights from the active diagram controller via the validation registry.

Concrete notation subclasses must override the class-side canBeExecutedInEditor: to scope the command to editors of their own plugin or profile; otherwise the command is never offered in the Model menu.
"
Class {
	#name : 'OPRemoveValidationHighlightsCommand',
	#superclass : 'OPModelCommand',
	#category : 'OpenPonk-Validation-Commands',
	#package : 'OpenPonk-Validation',
	#tag : 'Commands'
}

{ #category : 'testing' }
OPRemoveValidationHighlightsCommand class >> isAbstract [

	^ self == OPRemoveValidationHighlightsCommand
]

{ #category : 'accessing' }
OPRemoveValidationHighlightsCommand >> defaultMenuItemName [

	^ 'Remove highlights'
]

{ #category : 'execution' }
OPRemoveValidationHighlightsCommand >> execute [

	OPValidationRegistry default clearHighlightsFor: self diagramController
]
