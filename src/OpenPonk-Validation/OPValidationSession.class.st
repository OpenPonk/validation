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
		'hasActiveHighlights',
		'selectionHighlighter',
		'isStale',
		'autoRefreshEnabled',
		'autoRefreshDelayMilliseconds',
		'slowRunCount',
		'autoRefreshPausedReason',
		'pendingRefreshProcess',
		'pendingRefreshToken',
		'uiDispatcher',
		'autoRefreshScheduler',
		'durationMeasurer',
		'offDiagramObjects'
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
			results referencedObjects do: [ :eachObject |
				(self highlightColorForModel: eachObject) ifNotNil: [ :color |
					self highlighter highlightStrokeOfModel: eachObject color: color ] ] ]
]

{ #category : 'accessing' }
OPValidationSession >> autoRefreshDelayMilliseconds [

	^ autoRefreshDelayMilliseconds
]

{ #category : 'accessing' }
OPValidationSession >> autoRefreshDelayMilliseconds: aMilliseconds [

	autoRefreshDelayMilliseconds := aMilliseconds
]

{ #category : 'accessing' }
OPValidationSession >> autoRefreshEnabled [

	^ autoRefreshEnabled
]

{ #category : 'accessing' }
OPValidationSession >> autoRefreshEnabled: aBoolean [

	autoRefreshEnabled = aBoolean ifTrue: [ ^ self ].
	autoRefreshEnabled := aBoolean.
	aBoolean
		ifTrue: [
				slowRunCount := 0.
				autoRefreshPausedReason := nil.
				self invokeCallback: #autoRefreshChanged with: true.
				(isActive and: [ isStale ]) ifTrue: [ self runAutoRefresh ] ]
		ifFalse: [
				self cancelScheduledAutoRefresh.
				autoRefreshPausedReason := nil.
				self invokeCallback: #autoRefreshChanged with: false ]
]

{ #category : 'accessing' }
OPValidationSession >> autoRefreshPausedReason [

	^ autoRefreshPausedReason
]

{ #category : 'accessing' }
OPValidationSession >> autoRefreshScheduler: aBlock [

	autoRefreshScheduler := aBlock
]

{ #category : 'private' }
OPValidationSession >> cancelScheduledAutoRefresh [

	| scheduledProcess |
	pendingRefreshToken := pendingRefreshToken + 1.
	scheduledProcess := pendingRefreshProcess.
	pendingRefreshProcess := nil.
	(scheduledProcess isNotNil and: [ scheduledProcess ~~ Processor activeProcess ]) ifTrue: [ scheduledProcess terminate ]
]

{ #category : 'actions' }
OPValidationSession >> clearHighlights [

	selectedObject := nil.
	hasActiveHighlights := false.
	selectionHighlighter ifNotNil: [ :activeSelectionHighlighter | activeSelectionHighlighter clearAll ].
	highlighter ifNotNil: [ :activeHighlighter | activeHighlighter clearAll ].
	self invokeCallback: #highlightsCleared
]

{ #category : 'actions' }
OPValidationSession >> close [

	isActive ifFalse: [ ^ self ].
	isActive := false.
	self cancelScheduledAutoRefresh.
	self clearHighlights.
	self unsubscribeFromDiagram.
	isStale := false.
	self invokeCallback: #closed
]

{ #category : 'private' }
OPValidationSession >> computeOffDiagramObjects [

	| currentOffDiagram |
	currentOffDiagram := IdentitySet new.
	results referencedObjects
		select: [ :eachObject | self isObjectOffDiagram: eachObject ]
		thenDo: [ :eachObject | currentOffDiagram add: eachObject ].
	^ currentOffDiagram
]

{ #category : 'constants' }
OPValidationSession >> defaultAutoRefreshDelayMilliseconds [

	^ 250
]

{ #category : 'private' }
OPValidationSession >> defaultAutoRefreshScheduler [

	^ [ :delayMilliseconds :actionBlock |
		  [
			  (Delay forMilliseconds: delayMilliseconds) wait.
			  self dispatchToUI: actionBlock ] forkAt: Processor userBackgroundPriority named: 'OPValidationSession auto-refresh' ]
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
OPValidationSession >> diagramViewModel [

	^ diagramController ifNotNil: [ :controller | controller viewModel ]
]

{ #category : 'private' }
OPValidationSession >> dispatchToUI: aBlock [

	uiDispatcher ifNil: [ UIManager default defer: aBlock ] ifNotNil: [ :dispatcher | dispatcher value: aBlock ]
]

{ #category : 'accessing' }
OPValidationSession >> durationMeasurer: aBlock [

	durationMeasurer := aBlock
]

{ #category : 'accessing' }
OPValidationSession >> errorHighlightColor [

	^ self diagramTheme errorColor
]

{ #category : 'private' }
OPValidationSession >> executeValidationPreservingSelection: preservesSelection [

	| newResults elapsedMilliseconds |
	self cancelScheduledAutoRefresh.
	newResults := nil.
	elapsedMilliseconds := self measureMilliseconds: [ newResults := validator validate: self diagramModel ].
	results := newResults.
	offDiagramObjects := self computeOffDiagramObjects.
	self updateStaleState: false.
	self reconcileSelectionAfterValidationPreserving: preservesSelection.
	hasActiveHighlights ifTrue: [ self applyResultHighlights ].
	self recordValidationDuration: elapsedMilliseconds.
	self invokeCallback: #resultsUpdated with: results.
	^ results
]

{ #category : 'private' }
OPValidationSession >> handleEditorClosed: anAnnouncement [

	anAnnouncement editor == diagramController editor ifTrue: [ self close ]
]

{ #category : 'private' }
OPValidationSession >> handleExternalModelChange [

	self pruneRemovedObjects.
	self updateStaleState: true.
	self invokeCallback: #resultsPruned with: results.
	autoRefreshEnabled ifTrue: [ self scheduleAutoRefresh ]
]

{ #category : 'private' }
OPValidationSession >> handleModelAnnouncement: anAnnouncement [

	isActive ifFalse: [ ^ self ].
	(self undoManager isNotNil and: [ self undoManager isBusy ]) ifTrue: [ ^ self ].
	self handleExternalModelChange
]

{ #category : 'private' }
OPValidationSession >> handleProjectModelAnnouncement: anAnnouncement [

	| affectedModel |
	isActive ifFalse: [ ^ self ].
	(self undoManager isNotNil and: [ self undoManager isBusy ]) ifTrue: [ ^ self ].
	affectedModel := anAnnouncement model.
	affectedModel ifNil: [ ^ self ].
	(affectedModel == self diagramModel or: [
		 (results referencedObjects includes: affectedModel) or: [ (validator liveObjectsIn: self diagramModel) includes: affectedModel ] ])
		ifTrue: [ self handleExternalModelChange ]
]

{ #category : 'private' }
OPValidationSession >> handleUndoRedoChanged: anAnnouncement [

	| command |
	isActive ifFalse: [ ^ self ].
	command := anAnnouncement command.
	command ifNil: [ ^ self ].
	(command affectsRootModel: self diagramModel)
		ifTrue: [ self handleExternalModelChange ]
		ifFalse: [ self refreshOffDiagramObjects ]
]

{ #category : 'constants' }
OPValidationSession >> hardSlowRunThresholdMilliseconds [

	^ 500
]

{ #category : 'private' }
OPValidationSession >> hasSelectionHighlightFor: anObject [

	^ (diagramController appearanceCoordinator targetsForLayerKey: self selectionHighlighter layerKey) includes: anObject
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

	^ highlighter ifNil: [
			  highlighter := OPDiagramHighlighter
				                 on: diagramController
				                 layer: #validationSeverity
				                 priority: OPDiagramHighlighter validationSeverityPriority ]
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
	offDiagramObjects := IdentitySet new.
	isActive := false.
	hasActiveHighlights := false.
	isStale := false.
	autoRefreshEnabled := true.
	autoRefreshDelayMilliseconds := self defaultAutoRefreshDelayMilliseconds.
	slowRunCount := 0.
	pendingRefreshToken := 0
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

{ #category : 'testing' }
OPValidationSession >> isObjectOffDiagram: anObject [

	anObject ifNil: [ ^ false ].
	anObject == self diagramModel ifTrue: [ ^ false ].
	(diagramController hasSupportForModel: anObject) ifFalse: [ ^ false ].
	^ (diagramController hasControllerForModel: anObject) not
]

{ #category : 'accessing' }
OPValidationSession >> isStale [

	^ isStale
]

{ #category : 'private' }
OPValidationSession >> measureMilliseconds: aBlock [

	durationMeasurer ifNotNil: [ :measurer | ^ measurer value: aBlock ].
	^ Time millisecondsToRun: aBlock
]

{ #category : 'callbacks' }
OPValidationSession >> onAutoRefreshChanged: aBlock [

	callbacks at: #autoRefreshChanged put: aBlock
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
OPValidationSession >> onResultsPruned: aBlock [

	callbacks at: #resultsPruned put: aBlock
]

{ #category : 'callbacks' }
OPValidationSession >> onResultsUpdated: aBlock [

	callbacks at: #resultsUpdated put: aBlock
]

{ #category : 'callbacks' }
OPValidationSession >> onStaleStateChanged: aBlock [

	callbacks at: #staleStateChanged put: aBlock
]

{ #category : 'callbacks' }
OPValidationSession >> onVisibilityChanged: aBlock [

	callbacks at: #visibilityChanged put: aBlock
]

{ #category : 'private' }
OPValidationSession >> pauseAutoRefreshWithReason: aReasonString [

	self cancelScheduledAutoRefresh.
	autoRefreshEnabled := false.
	autoRefreshPausedReason := aReasonString.
	self invokeCallback: #autoRefreshChanged with: false
]

{ #category : 'accessing' }
OPValidationSession >> project [

	^ diagramController ifNotNil: [ :controller |
		  controller projectController ifNotNil: [ :projectController | projectController project ] ]
]

{ #category : 'private' }
OPValidationSession >> pruneRemovedObjects [

	| liveObjects removedObjects |
	liveObjects := validator liveObjectsIn: self diagramModel.
	removedObjects := results referencedObjects reject: [ :eachObject | liveObjects includes: eachObject ].
	removedObjects do: [ :eachRemoved |
			highlighter ifNotNil: [ :activeHighlighter | activeHighlighter restoreModel: eachRemoved ].
			selectionHighlighter ifNotNil: [ :activeSelectionHighlighter | activeSelectionHighlighter restoreModel: eachRemoved ] ].
	(selectedObject isNotNil and: [ (liveObjects includes: selectedObject) not ]) ifTrue: [ selectedObject := nil ].
	results := results prunedToLiveObjects: liveObjects.
	offDiagramObjects := self computeOffDiagramObjects
]

{ #category : 'private' }
OPValidationSession >> reconcileSelectionAfterValidationPreserving: preservesSelection [

	preservesSelection
		ifTrue: [
				(selectedObject isNotNil and: [ (results referencedObjects includes: selectedObject) not ]) ifTrue: [
						selectedObject := nil.
						selectionHighlighter ifNotNil: [ :activeSelectionHighlighter | activeSelectionHighlighter clearAll ] ] ]
		ifFalse: [
				selectedObject := nil.
				selectionHighlighter ifNotNil: [ :activeSelectionHighlighter | activeSelectionHighlighter clearAll ].
				hasActiveHighlights := true ]
]

{ #category : 'private' }
OPValidationSession >> recordValidationDuration: elapsedMilliseconds [

	autoRefreshEnabled ifFalse: [ ^ self ].
	elapsedMilliseconds > self hardSlowRunThresholdMilliseconds ifTrue: [
			self pauseAutoRefreshWithReason: 'Auto-refresh paused (validation took over 500 ms)'.
			^ self ].
	elapsedMilliseconds > self slowRunThresholdMilliseconds ifFalse: [
			slowRunCount := 0.
			^ self ].
	slowRunCount := slowRunCount + 1.
	slowRunCount >= self slowRunLimit ifTrue: [ self pauseAutoRefreshWithReason: 'Auto-refresh paused (slow validation)' ]
]

{ #category : 'private' }
OPValidationSession >> refreshHighlightsForTheme [

	hasActiveHighlights ifTrue: [ self applyResultHighlights ].
	selectedObject ifNotNil: [ :object |
		self selectionHighlighter highlightStrokeOfModel: object color: self selectionHighlightColor ]
]

{ #category : 'private' }
OPValidationSession >> refreshOffDiagramObjects [

	| currentOffDiagram |
	currentOffDiagram := self computeOffDiagramObjects.
	currentOffDiagram = offDiagramObjects ifTrue: [ ^ self ].
	offDiagramObjects := currentOffDiagram.
	self invokeCallback: #visibilityChanged
]

{ #category : 'accessing' }
OPValidationSession >> results [

	^ results
]

{ #category : 'actions' }
OPValidationSession >> run [

	^ self executeValidationPreservingSelection: false
]

{ #category : 'actions' }
OPValidationSession >> runAutoRefresh [

	^ self executeValidationPreservingSelection: true
]

{ #category : 'private' }
OPValidationSession >> runScheduledAutoRefreshForToken: aToken [

	(isActive and: [ autoRefreshEnabled and: [ pendingRefreshToken = aToken ] ]) ifFalse: [ ^ self ].
	pendingRefreshProcess := nil.
	self runAutoRefresh
]

{ #category : 'private' }
OPValidationSession >> scheduleAutoRefresh [

	| token actionBlock scheduler |
	self cancelScheduledAutoRefresh.
	pendingRefreshToken := pendingRefreshToken + 1.
	token := pendingRefreshToken.
	actionBlock := [ self runScheduledAutoRefreshForToken: token ].
	scheduler := autoRefreshScheduler ifNil: [ self defaultAutoRefreshScheduler ].
	pendingRefreshProcess := scheduler value: autoRefreshDelayMilliseconds value: actionBlock
]

{ #category : 'actions' }
OPValidationSession >> selectObject: anObjectOrNil [

	(selectedObject = anObjectOrNil and: [ anObjectOrNil isNil or: [ self hasSelectionHighlightFor: anObjectOrNil ] ]) ifTrue: [
		^ self ].
	selectedObject := anObjectOrNil.
	self selectionHighlighter replaceHighlightsDuring: [
		anObjectOrNil ifNotNil: [ self selectionHighlighter highlightStrokeOfModel: anObjectOrNil color: self selectionHighlightColor ] ]
]

{ #category : 'accessing' }
OPValidationSession >> selectedObject [

	^ selectedObject
]

{ #category : 'accessing' }
OPValidationSession >> selectionHighlightColor [

	^ self diagramTheme selectionHighlightColor
]

{ #category : 'accessing' }
OPValidationSession >> selectionHighlighter [

	^ selectionHighlighter ifNil: [
			  selectionHighlighter := OPDiagramHighlighter
				                          on: diagramController
				                          layer: #validationSelection
				                          priority: OPDiagramHighlighter validationSelectionPriority ]
]

{ #category : 'constants' }
OPValidationSession >> slowRunLimit [

	^ 3
]

{ #category : 'constants' }
OPValidationSession >> slowRunThresholdMilliseconds [

	^ 100
]

{ #category : 'actions' }
OPValidationSession >> start [

	isActive ifTrue: [ ^ self ].
	isActive := true.
	self subscribeToDiagram
]

{ #category : 'private' }
OPValidationSession >> subscribeToDiagram [

	self undoManager ifNotNil: [ :activeUndoManager |
		activeUndoManager announcer weak when: OPUndoRedoChanged send: #handleUndoRedoChanged: to: self ].
	self diagramViewModel ifNotNil: [ :activeViewModel |
			activeViewModel announcer weak
				when: OPModelChanged send: #handleModelAnnouncement: to: self;
				when: OPModelContentReplaced send: #handleModelAnnouncement: to: self ].
	self project ifNotNil: [ :activeProject |
			activeProject announcer weak
				when: OPModelAdded send: #handleProjectModelAnnouncement: to: self;
				when: OPModelRemoved send: #handleProjectModelAnnouncement: to: self ].
	diagramController workbenchAnnouncer ifNotNil: [ :workbenchAnnouncer |
		workbenchAnnouncer weak when: OPEditorClosed send: #handleEditorClosed: to: self ].
	OPDiagramTheme announcer weak when: OPThemeChanged send: #refreshHighlightsForTheme to: self
]

{ #category : 'accessing' }
OPValidationSession >> uiDispatcher: aBlock [

	uiDispatcher := aBlock
]

{ #category : 'accessing' }
OPValidationSession >> undoManager [

	^ diagramController ifNotNil: [ :controller | controller projectController ifNotNil: [ controller undoManager ] ]
]

{ #category : 'private' }
OPValidationSession >> unsubscribeFromDiagram [

	self undoManager ifNotNil: [ :activeUndoManager | activeUndoManager announcer unsubscribe: self ].
	self diagramViewModel ifNotNil: [ :activeViewModel | activeViewModel announcer unsubscribe: self ].
	self project ifNotNil: [ :activeProject | activeProject announcer unsubscribe: self ].
	diagramController workbenchAnnouncer ifNotNil: [ :workbenchAnnouncer | workbenchAnnouncer unsubscribe: self ].
	OPDiagramTheme announcer unsubscribe: self
]

{ #category : 'private' }
OPValidationSession >> updateStaleState: aBoolean [

	isStale = aBoolean ifTrue: [ ^ self ].
	isStale := aBoolean.
	self invokeCallback: #staleStateChanged with: aBoolean
]

{ #category : 'accessing' }
OPValidationSession >> validator [

	^ validator
]

{ #category : 'accessing' }
OPValidationSession >> validator: aModelValidator [

	| wasAutoPaused |
	wasAutoPaused := autoRefreshPausedReason isNotNil.
	validator := aModelValidator.
	slowRunCount := 0.
	autoRefreshPausedReason := nil.
	wasAutoPaused ifFalse: [ ^ self ].
	autoRefreshEnabled := true.
	self invokeCallback: #autoRefreshChanged with: true
]

{ #category : 'accessing' }
OPValidationSession >> warningHighlightColor [

	^ self diagramTheme warningColor
]
