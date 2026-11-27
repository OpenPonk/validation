"
Registry mapping open diagram controllers to their active validation results windows. Prevents duplicate validation windows for the same diagram controller, clears active highlights on request, and prunes closed windows automatically on lookup.
"
Class {
	#name : 'OPValidationRegistry',
	#superclass : 'Object',
	#instVars : [
		'openGuis'
	],
	#classInstVars : [
		'default'
	],
	#category : 'OpenPonk-Validation-Validation',
	#package : 'OpenPonk-Validation',
	#tag : 'Validation'
}

{ #category : 'accessing' }
OPValidationRegistry class >> default [

	^ default ifNil: [ default := self new ]
]

{ #category : 'initialization' }
OPValidationRegistry class >> resetDefault [

	default := nil
]

{ #category : 'accessing' }
OPValidationRegistry class >> setDefault: aRegistry [

	default := aRegistry
]

{ #category : 'managing' }
OPValidationRegistry >> clearHighlightsFor: aDiagramController [

	| activeGui |
	activeGui := self guiFor: aDiagramController ifAbsent: [ ^ self ].
	activeGui clearHighlights
]

{ #category : 'managing' }
OPValidationRegistry >> closeAll [

	| activeGuis |
	activeGuis := openGuis values copy.
	openGuis removeAll.
	activeGuis select: [ :eachGui | eachGui isOpen ] thenDo: [ :eachGui | eachGui close ]
]

{ #category : 'accessing' }
OPValidationRegistry >> guiFor: aDiagramController ifAbsent: aBlock [

	| existingGui |
	existingGui := openGuis at: aDiagramController ifAbsent: [ ^ aBlock value ].
	existingGui isOpen ifTrue: [ ^ existingGui ].
	openGuis removeKey: aDiagramController.
	^ aBlock value
]

{ #category : 'accessing' }
OPValidationRegistry >> guiFor: aDiagramController ifAbsentPut: aBlock [

	^ self guiFor: aDiagramController ifAbsent: [
			  | newGui |
			  newGui := aBlock value.
			  self register: newGui for: aDiagramController.
			  newGui ]
]

{ #category : 'initialization' }
OPValidationRegistry >> initialize [

	super initialize.
	openGuis := IdentityDictionary new
]

{ #category : 'accessing' }
OPValidationRegistry >> openGuis [

	self pruneClosedGuis.
	^ openGuis values asArray
]

{ #category : 'managing' }
OPValidationRegistry >> pruneClosedGuis [

	openGuis keys copy
		reject: [ :eachController | (openGuis at: eachController) isOpen ]
		thenDo: [ :eachController | openGuis removeKey: eachController ]
]

{ #category : 'managing' }
OPValidationRegistry >> register: aValidationGui for: aDiagramController [

	aDiagramController ifNil: [ ^ self ].
	openGuis at: aDiagramController put: aValidationGui
]

{ #category : 'managing' }
OPValidationRegistry >> unregister: aValidationGui [

	openGuis keys copy
		select: [ :eachController | (openGuis at: eachController) == aValidationGui ]
		thenDo: [ :eachController | openGuis removeKey: eachController ]
]

{ #category : 'managing' }
OPValidationRegistry >> unregisterController: aDiagramController [

	openGuis removeKey: aDiagramController ifAbsent: [ ]
]
