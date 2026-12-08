"
Headless coordinator binding a diagram controller, a model validator, and a diagram highlighter. Executes validation runs, applies lossless transient severity and selection highlights, and cleans up highlights automatically on clear or editor close.
"
Class {
	#name : 'OPValidationSession',
	#superclass : 'Object',
	#instVars : [
		'diagramController',
		'validator',
		'highlighter',
		'results',
		'selectedObject',
		'callbacks',
		'isActive',
		'hasActiveHighlights'
	],
	#category : 'OpenPonk-Validation-Validation',
	#package : 'OpenPonk-Validation',
	#tag : 'Validation'
}

{ #category : 'instance creation' }
OPValidationSession class >> diagramController: aDiagramController validator: aValidator [

	^ self new
		  diagramController: aDiagramController;
		  validator: aValidator;
		  yourself
]

{ #category : 'private' }
OPValidationSession >> applyResultHighlights [

	self highlighter replaceHighlightsDuring: [
			diagramController controllers do: [ :eachController |
					(self highlightColorForModel: eachController model) ifNotNil: [ :color |
						self highlighter highlightStrokeOfController: eachController color: color ] ] ]
]

{ #category : 'actions' }
OPValidationSession >> clearHighlights [

	selectedObject := nil.
	hasActiveHighlights := false.
	highlighter ifNotNil: [ :activeHighlighter | activeHighlighter clearAll ].
	self invokeCallback: #highlightsCleared
]

{ #category : 'actions' }
OPValidationSession >> close [

	isActive ifFalse: [ ^ self ].
	isActive := false.
	self clearHighlights.
	self unsubscribeFromDiagram.
	self invokeCallback: #closed
]

{ #category : 'accessing' }
OPValidationSession >> diagramController [

	^ diagramController
]

{ #category : 'accessing' }
OPValidationSession >> diagramController: aDiagramController [

	diagramController := aDiagramController
]

{ #category : 'accessing' }
OPValidationSession >> diagramModel [

	^ diagramController model
]

{ #category : 'accessing' }
OPValidationSession >> diagramTheme [

	^ diagramController diagramElement ifExists: [ :diagram | diagram diagramTheme ] else: [ OPDiagramTheme current ]
]

{ #category : 'accessing' }
OPValidationSession >> errorHighlightColor [

	^ self diagramTheme errorColor
]

{ #category : 'private' }
OPValidationSession >> handleEditorClosed: anAnnouncement [

	anAnnouncement editor == diagramController editor ifTrue: [ self close ]
]

{ #category : 'private' }
OPValidationSession >> highlightColorForModel: aModelObject [

	^ self highlightColorForSeverity: (results highestSeverityFor: aModelObject)
]

{ #category : 'private' }
OPValidationSession >> highlightColorForSeverity: aSeveritySymbol [

	aSeveritySymbol == #error ifTrue: [ ^ self errorHighlightColor ].
	aSeveritySymbol == #warning ifTrue: [ ^ self warningHighlightColor ].
	aSeveritySymbol == #info ifTrue: [ ^ self infoHighlightColor ].
	^ nil
]

{ #category : 'accessing' }
OPValidationSession >> highlighter [

	^ highlighter ifNil: [ highlighter := OPDiagramHighlighter on: diagramController ]
]

{ #category : 'accessing' }
OPValidationSession >> infoHighlightColor [

	^ self diagramTheme infoColor
]

{ #category : 'initialization' }
OPValidationSession >> initialize [

	super initialize.
	results := OPValidationResults new.
	callbacks := IdentityDictionary new.
	isActive := false.
	hasActiveHighlights := false
]

{ #category : 'private' }
OPValidationSession >> invokeCallback: aKey [

	callbacks at: aKey ifPresent: [ :aBlock | aBlock value ]
]

{ #category : 'private' }
OPValidationSession >> invokeCallback: aKey with: anArgument [

	callbacks at: aKey ifPresent: [ :aBlock | aBlock cull: anArgument ]
]

{ #category : 'accessing' }
OPValidationSession >> isActive [

	^ isActive
]

{ #category : 'callbacks' }
OPValidationSession >> onClosed: aBlock [

	callbacks at: #closed put: aBlock
]

{ #category : 'callbacks' }
OPValidationSession >> onHighlightsCleared: aBlock [

	callbacks at: #highlightsCleared put: aBlock
]

{ #category : 'callbacks' }
OPValidationSession >> onResultsUpdated: aBlock [

	callbacks at: #resultsUpdated put: aBlock
]

{ #category : 'private' }
OPValidationSession >> refreshHighlightsForTheme [

	hasActiveHighlights ifTrue: [ self applyResultHighlights ].
	selectedObject ifNotNil: [ :object | self highlighter highlightStrokeOfModel: object color: self selectionHighlightColor ]
]

{ #category : 'private' }
OPValidationSession >> restoreHighlightForObject: aModelObject [

	(self highlightColorForModel: aModelObject)
		ifNil: [ self highlighter restoreModel: aModelObject ]
		ifNotNil: [ :color | self highlighter highlightStrokeOfModel: aModelObject color: color ]
]

{ #category : 'accessing' }
OPValidationSession >> results [

	^ results
]

{ #category : 'actions' }
OPValidationSession >> run [

	selectedObject := nil.
	results := validator validate: self diagramModel.
	hasActiveHighlights := true.
	self applyResultHighlights.
	self invokeCallback: #resultsUpdated with: results.
	^ results
]

{ #category : 'actions' }
OPValidationSession >> selectObject: anObjectOrNil [

	| previousObject |
	previousObject := selectedObject.
	previousObject = anObjectOrNil ifTrue: [ ^ self ].
	selectedObject := anObjectOrNil.
	previousObject ifNotNil: [ self restoreHighlightForObject: previousObject ].
	anObjectOrNil ifNotNil: [ self highlighter highlightStrokeOfModel: anObjectOrNil color: self selectionHighlightColor ]
]

{ #category : 'accessing' }
OPValidationSession >> selectionHighlightColor [

	^ self diagramTheme selectionHighlightColor
]

{ #category : 'actions' }
OPValidationSession >> start [

	isActive ifTrue: [ ^ self ].
	isActive := true.
	self subscribeToDiagram
]

{ #category : 'private' }
OPValidationSession >> subscribeToDiagram [

	diagramController workbenchAnnouncer ifNotNil: [ :workbenchAnnouncer |
		workbenchAnnouncer weak when: OPEditorClosed send: #handleEditorClosed: to: self ].
	OPDiagramTheme announcer weak when: OPThemeChanged send: #refreshHighlightsForTheme to: self
]

{ #category : 'private' }
OPValidationSession >> unsubscribeFromDiagram [

	diagramController workbenchAnnouncer ifNotNil: [ :workbenchAnnouncer | workbenchAnnouncer unsubscribe: self ].
	OPDiagramTheme announcer unsubscribe: self
]

{ #category : 'accessing' }
OPValidationSession >> validator [

	^ validator
]

{ #category : 'accessing' }
OPValidationSession >> validator: aModelValidator [

	validator := aModelValidator
]

{ #category : 'accessing' }
OPValidationSession >> warningHighlightColor [

	^ self diagramTheme warningColor
]
