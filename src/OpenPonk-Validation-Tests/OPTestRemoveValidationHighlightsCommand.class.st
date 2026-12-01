"
Concrete test highlight removal command used to verify OPRemoveValidationHighlightsCommand execution under Commander.
"
Class {
	#name : 'OPTestRemoveValidationHighlightsCommand',
	#superclass : 'OPRemoveValidationHighlightsCommand',
	#category : 'OpenPonk-Validation-Tests-Commands',
	#package : 'OpenPonk-Validation-Tests',
	#tag : 'Commands'
}

{ #category : 'testing' }
OPTestRemoveValidationHighlightsCommand class >> canBeExecutedInEditor: anEditor [

	^ anEditor plugin class = OPTestPlugin
]
