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
OPValidationSessionTest >> testAdaptiveSlowRunThresholdsAutoDisableAutoRefreshAndResetOnReenable [

	| durations autoRefreshStates undoManager firstViewModel |
	durations := OrderedCollection withAll: #( 120 130 140 ).
	autoRefreshStates := OrderedCollection new.
	firstViewModel := diagramController viewModelRegistry viewModelFor: firstEntity.
	undoManager := diagramController undoManager.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		durationMeasurer: [ :aBlock |
				aBlock value.
				durations removeFirst ];
		autoRefreshScheduler: [ :delayMilliseconds :actionBlock |
				actionBlock value.
				nil ];
		onAutoRefreshChanged: [ :isEnabled | autoRefreshStates add: isEnabled ];
		start;
		run.

	self assert: session autoRefreshEnabled description: 'First run above 100 ms must keep auto-refresh enabled'.
	session run.
	self assert: session autoRefreshEnabled description: 'Second run above 100 ms must keep auto-refresh enabled'.
	session run.
	self deny: session autoRefreshEnabled description: 'Third run above 100 ms must auto-disable auto-refresh'.
	self deny: session autoRefreshPausedReason identicalTo: nil.
	self assert: autoRefreshStates equals: (OrderedCollection with: false).

	"While disabled, edits mark stale without auto-running"
	undoManager inTransactionLabeled: 'Rename while paused' do: [
			undoManager execute: (OPPropertyChangeCommand
					 viewModel: firstViewModel
					 selector: #name
					 oldValue: 'ErrorEntity'
					 newValue: 'ValidEntity') ].
	self assert: session isStale description: 'Edits while auto-refresh is off must mark session stale'.
	self assert: session results size equals: 3.

	"Re-enabling resets budget and immediately refreshes stale results; single >500 ms run auto-disables immediately"
	durations add: 550.
	session autoRefreshEnabled: true.
	self deny: session isStale description: 'Re-enabling auto-refresh while stale must refresh immediately'.
	self assert: session results size equals: 2.
	self deny: session autoRefreshEnabled description: 'Single run above 500 ms must auto-disable auto-refresh immediately'.
	self deny: session autoRefreshPausedReason identicalTo: nil
]

{ #category : 'tests' }
OPValidationSessionTest >> testAutoRefreshClearsSelectionWhenFixedAndIgnoresUndoManagerClear [

	| undoManager firstViewModel firstShape |
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	firstShape borderColor: Color black.
	firstViewModel := diagramController viewModelRegistry viewModelFor: firstEntity.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		autoRefreshScheduler: [ :delayMilliseconds :actionBlock |
				actionBlock value.
				nil ];
		start;
		run;
		selectObject: firstEntity.

	self assert: firstShape borderColor equals: session selectionHighlightColor.

	undoManager := diagramController undoManager.
	undoManager clear.
	self deny: session isStale description: 'OPUndoManager>>#clear announces nil command and must not mark stale'.

	undoManager inTransactionLabeled: 'Fix selected entity' do: [
			undoManager execute: (OPPropertyChangeCommand
					 viewModel: firstViewModel
					 selector: #name
					 oldValue: 'ErrorEntity'
					 newValue: 'ValidEntity') ].

	self
		assert: session selectedObject isNil
		description: 'Auto-refresh must clear selection when selected object has no remaining diagnostics'.
	self assert: firstShape borderColor equals: Color black
]

{ #category : 'tests' }
OPValidationSessionTest >> testCoalescingAutoRefreshPreservesSelectionAndRespectsClearedHighlights [

	| undoManager scheduledActions firstViewModel firstShape |
	scheduledActions := OrderedCollection new.
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	firstShape borderColor: Color black.
	firstViewModel := diagramController viewModelRegistry viewModelFor: firstEntity.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		autoRefreshScheduler: [ :delayMilliseconds :actionBlock |
				scheduledActions add: actionBlock.
				nil ];
		start;
		run;
		selectObject: secondEntity.

	undoManager := diagramController undoManager.
	undoManager inTransactionLabeled: 'Edit 1' do: [
			undoManager execute: (OPPropertyChangeCommand
					 viewModel: firstViewModel
					 selector: #name
					 oldValue: 'ErrorEntity'
					 newValue: 'StillValid') ].
	undoManager inTransactionLabeled: 'Edit 2' do: [
			undoManager execute: (OPPropertyChangeCommand
					 viewModel: firstViewModel
					 selector: #name
					 oldValue: 'StillValid'
					 newValue: 'ValidEntity') ].

	self assert: scheduledActions size equals: 2.
	scheduledActions first value.
	self assert: session isStale description: 'Superseded scheduled refresh token must be ignored'.

	scheduledActions last value.
	self deny: session isStale description: 'Latest scheduled auto-refresh must complete'.
	self assert: session results size equals: 2.
	self assert: session selectedObject identicalTo: secondEntity.
	self assert: firstShape borderColor equals: Color black.
	self
		assert: (diagramController controllerForModel: secondEntity) roassalShape borderColor
		equals: session selectionHighlightColor.

	session clearHighlights.
	scheduledActions removeAll.
	undoManager
		undo;
		undo.
	scheduledActions last value.
	self assert: session results size equals: 3.
	self assert: firstShape borderColor equals: Color black
]

{ #category : 'tests' }
OPValidationSessionTest >> testDefaultAutoRefreshSchedulerDelaysDispatchesToUIAndCancelsOnDisable [

	| semaphore undoManager firstViewModel staleEvents |
	semaphore := Semaphore new.
	staleEvents := OrderedCollection new.
	firstViewModel := diagramController viewModelRegistry viewModelFor: firstEntity.
	undoManager := diagramController undoManager.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		autoRefreshDelayMilliseconds: 15;
		uiDispatcher: [ :aBlock |
				aBlock value.
				semaphore signal ];
		onStaleStateChanged: [ :stale | staleEvents add: stale ];
		start;
		run.
	self assert: session autoRefreshDelayMilliseconds equals: 15.

	"Trigger default one-shot scheduler and let it complete via uiDispatcher"
	undoManager inTransactionLabeled: 'Rename entity' do: [
			undoManager execute: (OPPropertyChangeCommand
					 viewModel: firstViewModel
					 selector: #name
					 oldValue: 'ErrorEntity'
					 newValue: 'FixedEntity') ].
	self
		deny: (semaphore waitTimeoutMilliseconds: 2000)
		description: 'Default one-shot auto-refresh scheduler must dispatch to uiDispatcher'.
	self deny: session isStale description: 'Scheduled auto-refresh must clear stale state'.
	self assert: session results size equals: 2.
	self assert: staleEvents equals: (OrderedCollection with: true with: false).

	"Trigger a slower scheduled refresh and verify disabling terminates/cancels it before running"
	session autoRefreshDelayMilliseconds: 5000.
	undoManager undo.
	self assert: session isStale description: 'Undo must mark stale while debounce is pending'.
	session autoRefreshEnabled: false.
	session autoRefreshEnabled: false.
	self assert: session isStale description: 'Disabling auto-refresh must cancel pending scheduled run'
]

{ #category : 'tests' }
OPValidationSessionTest >> testDeletePrunesGhostResultsAndClearsSelectionWhileAutoRefreshRestoresOnUndo [

	| undoManager scheduledAction prunedCount restoredShape |
	scheduledAction := nil.
	prunedCount := 0.
	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		autoRefreshScheduler: [ :delayMilliseconds :actionBlock |
				scheduledAction := actionBlock.
				nil ];
		onResultsPruned: [ :prunedResults | prunedCount := prunedCount + 1 ];
		start;
		run;
		selectObject: firstEntity.

	undoManager := diagramController undoManager.
	undoManager
		inTransactionLabeled: 'Remove first entity'
		do: [
		undoManager execute: (OPRemoveModelElementCommand model: firstEntity projectController: diagramController projectController) ].

	self assert: prunedCount equals: 1.
	self assert: session isStale description: 'Session should be stale until coalesced auto-refresh runs'.
	self assert: session selectedObject isNil description: 'Deleting the selected object must clear selection'.
	self
		deny: (session results messages anySatisfy: [ :eachMessage | eachMessage objectReference == firstEntity ])
		description: 'Deleted entity must be pruned from results immediately'.
	self
		deny: (session results messages anySatisfy: [ :eachMessage | eachMessage objectReference == relation ])
		description: 'Cascade-deleted relation must also be pruned immediately'.
	self assertEmpty: (diagramController appearanceCoordinator targetsForLayerKey: session selectionHighlighter layerKey).
	self denyCollection: (diagramController appearanceCoordinator targetsForLayerKey: session highlighter layerKey) includesAny: {
			firstEntity.
			relation }.

	self deny: scheduledAction identicalTo: nil.
	scheduledAction value.
	self deny: session isStale description: 'Running scheduled auto-refresh must clear stale state'.
	self assert: session results size equals: 1.

	scheduledAction := nil.
	undoManager undo.
	self deny: scheduledAction identicalTo: nil.
	scheduledAction value.
	self assert: session results size equals: 3.
	restoredShape := (diagramController controllerForModel: firstEntity) roassalShape.
	self assert: restoredShape borderColor equals: session errorHighlightColor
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
OPValidationSessionTest >> testFastRunResetsSlowRunCountAndValidatorSwitchReenablesAutoPausedRefresh [

	| durations autoRefreshStates |
	durations := OrderedCollection withAll: #( 150 5 5 150 5 150 ).
	autoRefreshStates := OrderedCollection new.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		durationMeasurer: [ :aBlock |
				aBlock value.
				durations removeFirst ];
		autoRefreshScheduler: [ :delayMilliseconds :actionBlock |
				actionBlock value.
				nil ];
		onAutoRefreshChanged: [ :isEnabled | autoRefreshStates add: isEnabled ];
		start.

	6 timesRepeat: [ session run ].
	self
		assert: session autoRefreshEnabled
		description: 'Fast runs between isolated slow runs must reset slowRunCount and keep auto-refresh enabled'.
	self assertEmpty: autoRefreshStates.

	"Three consecutive slow runs must auto-pause auto-refresh"
	durations addAll: #( 150 150 150 ).
	3 timesRepeat: [ session run ].
	self deny: session autoRefreshEnabled description: 'Three consecutive slow runs must auto-pause auto-refresh'.
	self deny: session autoRefreshPausedReason identicalTo: nil.
	self assert: autoRefreshStates equals: (OrderedCollection with: false).

	"Switching validator after an auto-pause must re-enable auto-refresh"
	session validator: OPTestDiagramModelValidator new.
	self
		assert: session autoRefreshEnabled
		description: 'Switching validator must re-enable auto-refresh when previously auto-paused by a slow validator'.
	self assert: session autoRefreshPausedReason identicalTo: nil.
	self assert: autoRefreshStates equals: (OrderedCollection with: false with: true).

	"Manual user disable must remain disabled across validator switches"
	session autoRefreshEnabled: false.
	session validator: OPTestDiagramModelValidator new.
	self deny: session autoRefreshEnabled description: 'Switching validator must preserve manual user opt-out of auto-refresh'
]

{ #category : 'tests' }
OPValidationSessionTest >> testHiddenBeforeRunElementReceivesHighlightWhenLaterShown [

	| undoManager shownShape |
	undoManager := diagramController undoManager.
	undoManager
		inTransactionLabeled: 'Hide entity'
		do: [ undoManager execute: (OPHideDiagramElementCommand model: firstEntity diagramController: diagramController) ].
	self deny: (diagramController hasControllerForModel: firstEntity) description: 'Entity must be hidden before run'.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		start;
		run.

	self assert: (session isObjectOffDiagram: firstEntity) description: 'Hidden diagram-supported entity must report off-diagram'.
	self deny: (session isObjectOffDiagram: rootModel) description: 'Root model must not report off-diagram'.
	self deny: (session isObjectOffDiagram: Object new) description: 'Unsupported model object must not report off-diagram'.
	self deny: (session isObjectOffDiagram: nil) description: 'Nil must not report off-diagram'.

	undoManager undo.
	shownShape := (diagramController controllerForModel: firstEntity) roassalShape.
	self assert: shownShape borderColor equals: session errorHighlightColor.
	self deny: (session isObjectOffDiagram: firstEntity) description: 'Restored entity must no longer report off-diagram'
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
OPValidationSessionTest >> testLayoutOtherModelAndVisibilityCommandsDoNotMarkStale [

	| undoManager visibilityChangeCount scheduledCount firstElement otherModel otherViewModel initialBounds movedBounds |
	visibilityChangeCount := 0.
	scheduledCount := 0.
	otherModel := OPTestContainerModel new name: 'OtherRoot'.
	diagramController projectController project addModel: otherModel.
	otherViewModel := diagramController viewModelRegistry viewModelFor: otherModel.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		autoRefreshScheduler: [ :delayMilliseconds :actionBlock |
				scheduledCount := scheduledCount + 1.
				nil ];
		onVisibilityChanged: [ visibilityChangeCount := visibilityChangeCount + 1 ];
		start;
		run.

	undoManager := diagramController undoManager.
	firstElement := (diagramController controllerForModel: firstEntity) diagramElement.
	initialBounds := OPNodeBounds withPosition: 10 @ 10 extent: 50 @ 30.
	movedBounds := OPNodeBounds withPosition: 150 @ 150 extent: 50 @ 30.
	firstElement bounds: initialBounds.
	undoManager
		inTransactionLabeled: 'Move shape'
		do: [ undoManager execute: (OPChangeBoundsCommand element: firstElement oldBounds: initialBounds newBounds: movedBounds) ].
	self deny: session isStale description: 'Layout bounds edits must not mark validation stale'.
	self assert: scheduledCount equals: 0.
	self assert: visibilityChangeCount equals: 0.

	undoManager inTransactionLabeled: 'Rename other root' do: [
			undoManager execute: (OPPropertyChangeCommand
					 viewModel: otherViewModel
					 selector: #name
					 oldValue: 'OtherRoot'
					 newValue: 'OtherRootRenamed') ].
	self deny: session isStale description: 'Edits to another root model must not mark validation stale'.
	self assert: scheduledCount equals: 0.

	undoManager
		inTransactionLabeled: 'Hide first entity'
		do: [ undoManager execute: (OPHideDiagramElementCommand model: firstEntity diagramController: diagramController) ].
	self deny: session isStale description: 'Hiding an element must not mark validation stale'.
	self assert: scheduledCount equals: 0.
	self assert: visibilityChangeCount equals: 1.
	self assert: (session isObjectOffDiagram: firstEntity) description: 'Hidden entity must be flagged off-diagram'.

	undoManager undo.
	self deny: session isStale description: 'Undoing hide must not mark validation stale'.
	self assert: visibilityChangeCount equals: 2.
	self deny: (session isObjectOffDiagram: firstEntity) description: 'Shown entity must no longer be flagged off-diagram'
]

{ #category : 'tests' }
OPValidationSessionTest >> testNonUndoModelAnnouncementsIgnoredDuringBusyUndoTransactionAndUnsubscribedOnClose [

	| scheduledCount undoManager |
	scheduledCount := 0.
	undoManager := diagramController undoManager.
	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		autoRefreshScheduler: [ :delayMilliseconds :actionBlock |
				scheduledCount := scheduledCount + 1.
				nil ];
		start;
		run.

	"While undoManager is busy, direct viewModel announcements must not double-trigger"
	undoManager whileBusyDo: [ diagramController viewModel announcer announce: OPModelChanged new ].
	self assert: scheduledCount equals: 0.
	self deny: session isStale description: 'ViewModel announcements inside busy undo transaction must be ignored'.

	"Outside undoManager transaction, non-undo model announcement triggers reactivity"
	diagramController viewModel announcer announce: OPModelChanged new.
	self assert: scheduledCount equals: 1.
	self assert: session isStale description: 'Non-undo viewModel change must mark stale and schedule refresh'.

	session close.
	self
		deny: (undoManager announcer subscriptions subscriptions anySatisfy: [ :sub | sub subscriber == session ])
		description: 'Closing session must unsubscribe from undoManager announcer'.
	self
		deny: (diagramController viewModel announcer subscriptions subscriptions anySatisfy: [ :sub | sub subscriber == session ])
		description: 'Closing session must unsubscribe from viewModel announcer'.
	self
		deny:
		(diagramController projectController project announcer subscriptions subscriptions anySatisfy: [ :sub |
			 sub subscriber == session ])
		description: 'Closing session must unsubscribe from project announcer'
]

{ #category : 'tests' }
OPValidationSessionTest >> testProjectModelAnnouncementsReactOnlyToAffectedModelOutsideUndoTransactions [

	| project otherRoot scheduledCount thirdEntity |
	scheduledCount := 0.
	project := diagramController projectController project.
	otherRoot := OPTestContainerModel new name: 'UnrelatedRoot'.
	thirdEntity := OPTestEntityModel new name: 'ErrorEntity'.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		autoRefreshScheduler: [ :delayMilliseconds :actionBlock |
				scheduledCount := scheduledCount + 1.
				nil ];
		start;
		run.

	project announcer announce: (OPModelAdded model: otherRoot).
	self assert: scheduledCount equals: 0.
	self deny: session isStale description: 'Unrelated root model added to project must not affect validation session'.

	rootModel add: thirdEntity.
	project announcer announce: (OPModelAdded model: thirdEntity).
	self assert: scheduledCount equals: 1.
	self assert: session isStale description: 'Direct project addition of element inside validated model must trigger reactivity'.

	session run.
	scheduledCount := 0.
	diagramController undoManager whileBusyDo: [ project announcer announce: (OPModelRemoved model: firstEntity) ].
	self assert: scheduledCount equals: 0.
	self deny: session isStale description: 'Project announcements inside busy undo transaction must be ignored'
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
OPValidationSessionTest >> testSelectObjectReappliesHighlightWhenSelectionLayerWasCleared [

	| firstShape |
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	firstShape borderColor: Color black.

	session := OPValidationSession diagramController: diagramController validator: OPTestDiagramModelValidator new.
	session
		start;
		run;
		selectObject: firstEntity;
		selectObject: firstEntity.
	self assert: firstShape borderColor equals: session selectionHighlightColor.

	session selectionHighlighter clearAll.
	self assert: firstShape borderColor equals: session errorHighlightColor.

	session selectObject: firstEntity.
	self assert: firstShape borderColor equals: session selectionHighlightColor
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
