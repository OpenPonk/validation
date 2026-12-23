"
Registry mapping open diagram controllers to their active validation results windows. Prevents duplicate validation windows for the same diagram controller, clears active highlights on request, and prunes closed windows automatically on lookup.
"
Class {
	#name : 'OPValidationRegistry',
	#superclass : 'OPDiagramWindowRegistry',
	#category : 'OpenPonk-Validation-Validation',
	#package : 'OpenPonk-Validation',
	#tag : 'Validation'
}

{ #category : 'managing' }
OPValidationRegistry >> clearHighlightsFor: aDiagramController [

	| activeGui |
	activeGui := self guiFor: aDiagramController ifAbsent: [ ^ self ].
	activeGui clearHighlights
]
