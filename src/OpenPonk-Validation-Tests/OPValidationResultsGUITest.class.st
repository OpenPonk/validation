"
UI integration tests verifying the Spec 2 validation results window lifecycle, single-window reuse, validator switching, severity filtering, documentation links, row highlighting, and lossless close cleanup.
"
Class {
	#name : 'OPValidationResultsGUITest',
	#superclass : 'TestCase',
	#instVars : [
		'rootModel',
		'firstEntity',
		'secondEntity',
		'relation',
		'diagramController',
		'openWindowsBefore'
	],
	#category : 'OpenPonk-Validation-Tests-Validation',
	#package : 'OpenPonk-Validation-Tests',
	#tag : 'Validation'
}

{ #category : 'running' }
OPValidationResultsGUITest >> setUp [

	| project diagram projectController plugin editor |
	super setUp.
	openWindowsBefore := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet.
	OPValidationSettings resetDefault.
	OPValidationRegistry resetDefault.
	OPPluginRegistry setDefault: (OPPluginRegistry new
			 add: OPTestPlugin new;
			 yourself).
	rootModel := OPTestContainerModel new name: 'GUI Root'.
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
	project := OPProject named: 'Validation GUI Test'.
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
OPValidationResultsGUITest >> tearDown [

	OPValidationRegistry default closeAll.
	OPValidationRegistry resetDefault.
	OPValidationSettings resetDefault.
	self currentWorld submorphs
		select: [ :eachMorph | eachMorph isSystemWindow and: [ (openWindowsBefore includes: eachMorph) not ] ]
		thenDo: [ :eachWindow | eachWindow delete ].
	OPPluginRegistry resetDefault.
	diagramController := nil.
	relation := nil.
	secondEntity := nil.
	firstEntity := nil.
	rootModel := nil.
	openWindowsBefore := nil.
	super tearDown
]

{ #category : 'tests' }
OPValidationResultsGUITest >> testClosingEditorClosesValidationWindow [

	| gui |
	gui := OPValidationResultsGUI openForDiagramController: diagramController validator: OPTestDiagramModelValidator new.
	self assert: gui isOpen description: 'Validation GUI should be open before editor close'.

	diagramController workbenchAnnouncer announce: (OPEditorClosed new
			 editor: diagramController editor;
			 yourself).

	self deny: gui isOpen description: 'Closing editor must close its validation GUI'.
	self assertEmpty: OPValidationRegistry default openGuis
]

{ #category : 'tests' }
OPValidationResultsGUITest >> testEmptyResultsAndUnnamedModelTitleAndIdempotentOpen [

	| gui |
	rootModel name: ''.
	firstEntity name: 'CleanOne'.
	secondEntity name: 'CleanTwo'.

	gui := OPValidationResultsGUI
		       openForDiagramController: diagramController
		       validator: (OPTestDiagramModelValidator forCategory: #verification).

	self assert: gui window title equals: 'Validation Results'.
	self assert: gui summaryLabel label equals: 'No validation issues found.'.
	self assertEmpty: gui resultsTable items.

	gui open.
	self assert: gui isOpen description: 'Re-opening an already open validation GUI should keep it open'
]

{ #category : 'tests' }
OPValidationResultsGUITest >> testOpenDisplaysResultsSummaryAndHighlightsDiagram [

	| gui firstShape |
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	firstShape borderColor: Color black.

	gui := OPValidationResultsGUI openForDiagramController: diagramController validator: (OPTestDiagramModelValidator new
			        title: 'Custom Validation';
			        yourself).

	self assert: gui isOpen description: 'Validation GUI window should be open'.
	self assert: gui window title equals: 'Custom Validation - GUI Root'.
	self assert: gui resultsTable items size equals: 3.
	self assert: firstShape borderColor equals: OPDiagramTheme current errorColor.
	self assert: gui summaryLabel label equals: '3 messages (1 error, 1 warning, 1 info)'
]

{ #category : 'tests' }
OPValidationResultsGUITest >> testOpenReusesSingleWindowAndSwitchesValidator [

	| verificationValidator antipatternValidator firstGui secondGui |
	verificationValidator := (OPTestDiagramModelValidator forCategory: #verification)
		                         title: 'Verifications';
		                         yourself.
	antipatternValidator := (OPTestDiagramModelValidator forCategory: #antipattern)
		                        title: 'Anti-patterns';
		                        documentationUrl: 'https://example.org/antipatterns';
		                        yourself.

	firstGui := OPValidationResultsGUI openForDiagramController: diagramController validator: verificationValidator.
	self assert: firstGui resultsTable items size equals: 2.
	self assert: firstGui resultsTable columns size equals: 3.
	self deny: firstGui documentationLink isVisible description: 'General documentation link should stay hidden without URL'.

	secondGui := OPValidationResultsGUI openForDiagramController: diagramController validator: antipatternValidator.
	self assert: secondGui identicalTo: firstGui.
	self assert: secondGui window title equals: 'Anti-patterns - GUI Root'.
	self assert: secondGui resultsTable items size equals: 1.
	self assert: secondGui resultsTable columns size equals: 4.
	self
		assert: secondGui documentationLink isVisible
		description: 'General documentation link should show when validator provides URL'
]

{ #category : 'tests' }
OPValidationResultsGUITest >> testRowSelectionHighlightsAndWindowCloseRestoresOriginalBorders [

	| gui firstShape secondShape relationShape errorMessage |
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	secondShape := (diagramController controllerForModel: secondEntity) roassalShape.
	relationShape := (diagramController controllerForModel: relation) roassalShape.
	firstShape borderColor: Color black.
	secondShape borderColor: Color darkGray.
	relationShape color: Color gray.

	gui := OPValidationResultsGUI openForDiagramController: diagramController validator: OPTestDiagramModelValidator new.
	errorMessage := gui resultsTable items detect: #isError.

	gui resultsTable selectItem: errorMessage.
	self assert: firstShape borderColor equals: OPDiagramTheme current selectionHighlightColor.

	gui close.
	self deny: gui isOpen description: 'Closing GUI must close its window'.
	self assertEmpty: OPValidationRegistry default openGuis.
	self assert: firstShape borderColor equals: Color black.
	self assert: secondShape borderColor equals: Color darkGray.
	self assert: relationShape color equals: Color gray
]

{ #category : 'tests' }
OPValidationResultsGUITest >> testSeverityFilterRerunAndClearHighlightsButtons [

	| gui firstShape |
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	firstShape borderColor: Color black.

	gui := OPValidationResultsGUI openForDiagramController: diagramController validator: OPTestDiagramModelValidator new.

	gui severityFilter selectItem: 'Error'.
	self assert: gui resultsTable items size equals: 1.
	self assert: gui resultsTable items first isError description: 'Error filter should show only error messages'.

	gui severityFilter selectItem: 'Warning'.
	self assert: gui resultsTable items size equals: 1.
	self assert: gui resultsTable items first isWarning description: 'Warning filter should show only warning messages'.

	gui severityFilter selectItem: 'Info'.
	self assert: gui resultsTable items size equals: 1.
	self assert: gui resultsTable items first isInfo description: 'Info filter should show only info messages'.

	gui severityFilter selectItem: 'All'.
	self assert: gui resultsTable items size equals: 3.

	gui clearHighlightsButton click.
	self assert: firstShape borderColor equals: Color black.

	firstEntity name: 'FixedEntity'.
	gui rerunButton click.
	self assert: gui resultsTable items size equals: 2.
	self assert: firstShape borderColor equals: Color black
]

{ #category : 'tests' }
OPValidationResultsGUITest >> testThemeChangeRefreshesRerunIconAndHighlightsAndUnsubscribesOnClose [

	| lightTheme darkTheme customApp iconProvider currentIcon lightIcon darkIcon gui firstShape errorMessage |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	lightIcon := Form extent: 16 @ 16 depth: 32.
	lightIcon fillColor: Color red.
	darkIcon := Form extent: 16 @ 16 depth: 32.
	darkIcon fillColor: Color cyan.
	currentIcon := lightIcon.
	gui := nil.
	errorMessage := nil.
	iconProvider := Mock new.
	(iconProvider stub iconNamed: #smallUpdate) will: [ currentIcon ].
	customApp := OPApplication new.
	customApp instVarNamed: #iconProvider put: iconProvider.
	diagramController editor: nil.
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	firstShape borderColor: Color black.

	OPApplication use: customApp during: [
			OPDiagramTheme use: lightTheme during: [
					gui := OPValidationResultsGUI openForDiagramController: diagramController validator: OPTestDiagramModelValidator new.
					self assert: gui application identicalTo: customApp.
					self assert: gui rerunButton icon identicalTo: lightIcon.
					self assert: firstShape borderColor equals: lightTheme errorColor.
					errorMessage := gui resultsTable items detect: #isError.
					gui resultsTable selectItem: errorMessage.
					self assert: firstShape borderColor equals: lightTheme selectionHighlightColor ].

			currentIcon := darkIcon.
			OPDiagramTheme use: darkTheme during: [
					OPDiagramTheme announcer announce: (OPThemeChanged theme: darkTheme).
					self assert: gui rerunButton icon identicalTo: darkIcon.
					self assert: gui resultsTable selectedItem identicalTo: errorMessage.
					self assert: firstShape borderColor equals: darkTheme selectionHighlightColor ].

			gui close.
			self
				deny: (OPDiagramTheme announcer subscriptions subscriptions anySatisfy: [ :sub | sub subscriber == gui ])
				description: 'Closing validation GUI must unsubscribe from OPThemeChanged' ]
]

{ #category : 'tests' }
OPValidationResultsGUITest >> testThemeSubscriptionOnUnopenedWindowIsWeak [

	| unopenedGui unopenedWindow subscriptions subscription |
	unopenedGui := OPValidationResultsGUI new.
	[
		unopenedWindow := unopenedGui asWindow.
		self assert: unopenedWindow presenter identicalTo: unopenedGui.
		subscriptions := OPDiagramTheme announcer subscriptions subscriptions select: [ :each | each subscriber == unopenedGui ].
		self assert: subscriptions size equals: 1.
		subscription := subscriptions anyOne.
		self assert: subscription class identicalTo: WeakAnnouncementSubscription.
		self assert: subscription announcementClass identicalTo: OPThemeChanged.
		self assert: subscription subscriber identicalTo: unopenedGui.
		self assert: subscription action class identicalTo: WeakMessageSend.
		self assert: subscription action receiver identicalTo: unopenedGui.
		self assert: subscription action selector equals: #refreshTheme ] ensure: [ OPDiagramTheme announcer unsubscribe: unopenedGui ]
]
