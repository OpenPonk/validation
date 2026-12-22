"
Integration tests verifying headless validation sessions, lossless transient severity and selection highlighting via OPDiagramHighlighter, re-runs, and editor-close cleanup.
"
Class {
	#name : 'OPValidationSessionTest',
	#superclass : 'TestCase',
	#instVars : [
		'rootModel',
		'firstEntity',
		'secondEntity',
		'relation',
		'diagramController',
		'session'
	],
	#category : 'OpenPonk-Validation-Tests-Validation',
	#package : 'OpenPonk-Validation-Tests',
	#tag : 'Validation'
}

{ #category : 'running' }
OPValidationSessionTest >> setUp [

	| project diagram projectController plugin editor |
	super setUp.
	OPValidationSettings resetDefault.
	OPPluginRegistry setDefault: (OPPluginRegistry new
			 add: OPTestPlugin new;
			 yourself).
	rootModel := OPTestContainerModel new name: 'Root'.
	firstEntity := OPTestEntityModel new name: 'ErrorEntity'.
	secondEntity := OPTestEntityModel new name: 'InfoEntity'.
	relation := OPTestRelationModel new
		            source: firstEntity;
		            target: secondEntity;
		            yourself.
	rootModel
		add: firstEntity;
		add: secondEntity;
		add: relation.
	project := OPProject named: 'Validation Session Test'.
	project addModel: rootModel.
	diagram := OPOpenPonkDiagram forModelElement: rootModel.
	project addDiagram: diagram.
	projectController := OPProjectController forProject: project.
	plugin := OPPluginRegistry default plugins detect: [ :eachPlugin | eachPlugin isKindOf: OPTestPlugin ].
	editor := OPEditor on: plugin.
	diagramController := OPTestDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController
		editor: editor;
		workbenchAnnouncer: Announcer new;
		canvasPresenter: OPHeadlessCanvasPresenter new;
		diagramElement: diagram;
		model: rootModel.
	diagramController
		showInDiagramModel: firstEntity;
		showInDiagramModel: secondEntity;
		showInDiagramModel: relation
]

{ #category : 'running' }
OPValidationSessionTest >> tearDown [

	session ifNotNil: [ session close ].
	OPValidationSettings resetDefault.
	OPPluginRegistry resetDefault.
	session := nil.
	diagramController := nil.
	relation := nil.
	secondEntity := nil.
	firstEntity := nil.
	rootModel := nil.
	super tearDown
]

{ #category : 'tests' }
OPValidationSessionTest >> testEditorClosedAnnouncementClosesSessionAndClearsHighlights [

	| firstShape closedCount otherEditor |
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	firstShape borderColor: Color black.
	closedCount := 0.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		onClosed: [ closedCount := closedCount + 1 ];
		start;
		run.
	self assert: firstShape borderColor equals: session errorHighlightColor.
	self assert: session isActive description: 'Started session must be active'.

	otherEditor := OPEditor on: (OPPluginRegistry default plugins detect: [ :eachPlugin | eachPlugin isKindOf: OPTestPlugin ]).
	diagramController workbenchAnnouncer announce: (OPEditorClosed new
			 editor: otherEditor;
			 yourself).
	self assert: session isActive description: 'Closing an unrelated editor must not close session'.
	self assert: closedCount equals: 0.

	diagramController workbenchAnnouncer announce: (OPEditorClosed new
			 editor: diagramController editor;
			 yourself).
	self deny: session isActive description: 'Closing owning editor must close session'.
	self assert: closedCount equals: 1.
	self assert: firstShape borderColor equals: Color black.

	session close.
	self assert: closedCount equals: 1
]

{ #category : 'tests' }
OPValidationSessionTest >> testHighlightColorsMatchLightAndDarkThemesWithReadableContrast [

	| lightTheme darkTheme |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.

	OPDiagramTheme use: lightTheme during: [
			self assert: session errorHighlightColor equals: lightTheme errorColor.
			self assert: session warningHighlightColor equals: lightTheme warningColor.
			self assert: session infoHighlightColor equals: lightTheme infoColor.
			self assert: session selectionHighlightColor equals: lightTheme selectionHighlightColor ].

	OPDiagramTheme use: darkTheme during: [
			self assert: session errorHighlightColor equals: darkTheme errorColor.
			self assert: session warningHighlightColor equals: darkTheme warningColor.
			self assert: session infoHighlightColor equals: darkTheme infoColor.
			self assert: session selectionHighlightColor equals: darkTheme selectionHighlightColor.
			{
				session errorHighlightColor.
				session warningHighlightColor.
				session infoHighlightColor.
				session selectionHighlightColor } do: [ :eachColor |
					self
						assert: (darkTheme contrastRatioBetween: eachColor and: darkTheme canvasColor) >= 4.5
						description: 'Dark validation highlight must have >= 4.5 contrast against canvas'.
					self
						assert: (darkTheme contrastRatioBetween: eachColor and: darkTheme surfaceColor) >= 4.5
						description: 'Dark validation highlight must have >= 4.5 contrast against surface' ].
			diagramController diagramElement
				useDiagramTheme: lightTheme
				during: [ self assert: session errorHighlightColor equals: lightTheme errorColor ].
			diagramController diagramElement: OPNoShape instance.
			self assert: session errorHighlightColor equals: darkTheme errorColor ]
]

{ #category : 'tests' }
OPValidationSessionTest >> testRerunRestoresElementsWhoseViolationsWereFixed [

	| firstShape |
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	firstShape borderColor: Color black.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		start;
		run.
	self assert: firstShape borderColor equals: session errorHighlightColor.

	firstEntity name: 'ValidEntity'.
	session run.

	self assert: firstShape borderColor equals: Color black.
	self deny: (session results hasErrorsFor: firstEntity) description: 'Fixed entity should no longer have errors'
]

{ #category : 'tests' }
OPValidationSessionTest >> testRunAppliesSeverityHighlightsAndPreservesOriginalColorsOnClear [

	| firstShape secondShape relationShape updatedResults clearedNotified |
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	secondShape := (diagramController controllerForModel: secondEntity) roassalShape.
	relationShape := (diagramController controllerForModel: relation) roassalShape.
	firstShape borderColor: Color black.
	secondShape borderColor: Color darkGray.
	relationShape color: Color gray.

	updatedResults := nil.
	clearedNotified := false.
	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	self assert: session diagramController identicalTo: diagramController.
	session
		onResultsUpdated: [ :newResults | updatedResults := newResults ];
		onHighlightsCleared: [ clearedNotified := true ];
		start;
		start.

	session run.

	self assert: updatedResults identicalTo: session results.
	self assert: session results size equals: 3.
	self assert: firstShape borderColor equals: session errorHighlightColor.
	self assert: secondShape borderColor equals: session infoHighlightColor.
	self assert: relationShape color equals: session warningHighlightColor.

	session clearHighlights.

	self assert: clearedNotified description: 'Clearing highlights should notify callback'.
	self assert: firstShape borderColor equals: Color black.
	self assert: secondShape borderColor equals: Color darkGray.
	self assert: relationShape color equals: Color gray
]

{ #category : 'tests' }
OPValidationSessionTest >> testSelectObjectHighlightsGreenAndRestoresPreviousToSeverityOrOriginal [

	| thirdEntity firstShape secondShape thirdShape |
	thirdEntity := OPTestEntityModel new name: 'CleanEntity'.
	rootModel add: thirdEntity.
	diagramController showInDiagramModel: thirdEntity.

	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	secondShape := (diagramController controllerForModel: secondEntity) roassalShape.
	thirdShape := (diagramController controllerForModel: thirdEntity) roassalShape.
	firstShape borderColor: Color black.
	secondShape borderColor: Color darkGray.
	thirdShape borderColor: Color purple.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		start;
		run.

	session selectObject: firstEntity.
	self assert: firstShape borderColor equals: session selectionHighlightColor.

	session selectObject: secondEntity.
	self assert: firstShape borderColor equals: session errorHighlightColor.
	self assert: secondShape borderColor equals: session selectionHighlightColor.

	session selectObject: thirdEntity.
	self assert: secondShape borderColor equals: session infoHighlightColor.
	self assert: thirdShape borderColor equals: session selectionHighlightColor.

	session selectObject: nil.
	self assert: thirdShape borderColor equals: Color purple
]

{ #category : 'tests' }
OPValidationSessionTest >> testThemeChangeReappliesActiveAndSelectedHighlightsAndRespectsClearedState [

	| lightTheme darkTheme firstShape secondShape relationShape |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	secondShape := (diagramController controllerForModel: secondEntity) roassalShape.
	relationShape := (diagramController controllerForModel: relation) roassalShape.
	firstShape borderColor: Color black.
	secondShape borderColor: Color darkGray.
	relationShape color: Color gray.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	OPDiagramTheme use: lightTheme during: [
			session
				start;
				run;
				selectObject: firstEntity.
			self assert: firstShape borderColor equals: lightTheme selectionHighlightColor.
			self assert: secondShape borderColor equals: lightTheme infoColor.
			self assert: relationShape color equals: lightTheme warningColor ].

	OPDiagramTheme use: darkTheme during: [
			OPDiagramTheme announcer announce: (OPThemeChanged theme: darkTheme).
			self assert: firstShape borderColor equals: darkTheme selectionHighlightColor.
			self assert: secondShape borderColor equals: darkTheme infoColor.
			self assert: relationShape color equals: darkTheme warningColor ].

	session clearHighlights.
	self assert: firstShape borderColor equals: Color black.
	self assert: secondShape borderColor equals: Color darkGray.
	self assert: relationShape color equals: Color gray.

	OPDiagramTheme use: lightTheme during: [
			OPDiagramTheme announcer announce: (OPThemeChanged theme: lightTheme).
			self assert: firstShape borderColor equals: Color black.
			self assert: secondShape borderColor equals: Color darkGray.
			self assert: relationShape color equals: Color gray.
			session selectObject: firstEntity.
			self assert: firstShape borderColor equals: lightTheme selectionHighlightColor ].

	OPDiagramTheme use: darkTheme during: [
			OPDiagramTheme announcer announce: (OPThemeChanged theme: darkTheme).
			self assert: firstShape borderColor equals: darkTheme selectionHighlightColor.
			self assert: secondShape borderColor equals: Color darkGray.
			self assert: relationShape color equals: Color gray ].

	session close.
	self
		deny: (OPDiagramTheme announcer subscriptions subscriptions anySatisfy: [ :sub | sub subscriber == session ])
		description: 'Closing validation session must unsubscribe from OPThemeChanged'
]

{ #category : 'tests' }
OPValidationSessionTest >> testValidationSeverityAndSelectionLayersYieldToHigherPriorityLayers [

	| firstShape searchHighlighter simulationHighlighter |
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	firstShape borderColor: Color black.
	firstShape borderWidth: 1.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		start;
		run.
	self assert: session highlighter priority equals: OPDiagramHighlighter validationSeverityPriority.
	self assert: firstShape borderColor equals: session errorHighlightColor.

	searchHighlighter := OPDiagramHighlighter on: diagramController.
	searchHighlighter highlightStrokeOfModel: firstEntity color: Color orange width: 2.
	self assert: firstShape borderColor equals: Color orange.

	simulationHighlighter := OPDiagramHighlighter
		                         on: diagramController
		                         layer: #simulationState
		                         priority: OPDiagramHighlighter simulationStatePriority.
	simulationHighlighter highlightStrokeOfModel: firstEntity color: Color green width: 3.
	self assert: firstShape borderColor equals: Color green.
	self assert: firstShape border width equals: 3.

	"Selecting the row in validation must stay underneath active search and simulation highlights"
	session selectObject: firstEntity.
	self assert: firstShape borderColor equals: Color green.

	simulationHighlighter clearAll.
	self assert: firstShape borderColor equals: Color orange.
	self assert: firstShape border width equals: 2.

	"Clearing search reveals the active validation selection layer"
	searchHighlighter clearAll.
	self assert: firstShape borderColor equals: session selectionHighlightColor.
	self assert: firstShape border width equals: 1.

	"Deselecting in validation reveals the underlying validation severity layer"
	session selectObject: nil.
	self assert: firstShape borderColor equals: session errorHighlightColor.

	"Re-running validation clears any previous validation selection layer"
	session selectObject: secondEntity.
	session run.
	self assert: (diagramController controllerForModel: secondEntity) roassalShape borderColor equals: session infoHighlightColor
]
