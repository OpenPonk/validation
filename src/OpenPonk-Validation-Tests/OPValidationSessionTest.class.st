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
	self assert: firstShape borderColor equals: Color red.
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
OPValidationSessionTest >> testRerunRestoresElementsWhoseViolationsWereFixed [

	| firstShape |
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	firstShape borderColor: Color black.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		start;
		run.
	self assert: firstShape borderColor equals: Color red.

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
	self assert: firstShape borderColor equals: Color red.
	self assert: secondShape borderColor equals: Color blue.
	self assert: relationShape color equals: Color orange.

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
	self assert: firstShape borderColor equals: Color green.

	session selectObject: secondEntity.
	self assert: firstShape borderColor equals: Color red.
	self assert: secondShape borderColor equals: Color green.

	session selectObject: thirdEntity.
	self assert: secondShape borderColor equals: Color blue.
	self assert: thirdShape borderColor equals: Color green.

	session selectObject: nil.
	self assert: thirdShape borderColor equals: Color purple
]
