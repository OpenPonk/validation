"
Managed Spec 2 presenter displaying validation diagnostics for a diagram controller. Provides severity filtering, row selection highlighting, re-run and highlight clearing actions, optional per-message and general documentation links, and automatic cleanup on window close.
"
Class {
	#name : 'OPValidationResultsGUI',
	#superclass : 'SpPresenter',
	#instVars : [
		'diagramController',
		'session',
		'severityFilter',
		'summaryLabel',
		'rerunButton',
		'clearHighlightsButton',
		'resultsTable',
		'documentationLink',
		'hasDocumentationColumn',
		'autoRefreshCheckBox',
		'statusBannerLabel',
		'updatingAutoRefreshCheckBox',
		'updatingTableSelection'
	],
	#category : 'OpenPonk-Validation-Validation',
	#package : 'OpenPonk-Validation',
	#tag : 'Validation'
}

{ #category : 'instance creation' }
OPValidationResultsGUI class >> newForDiagramController: aDiagramController validator: aValidator [

	| targetApplication |
	targetApplication := aDiagramController editor ifNotNil: [ :editor | editor application ] ifNil: [ OPApplication current ].
	^ (self newApplication: targetApplication)
		  openWithDiagramController: aDiagramController validator: aValidator;
		  yourself
]

{ #category : 'instance creation' }
OPValidationResultsGUI class >> openForDiagramController: aDiagramController validator: aValidator [

	| validationGui wasAlreadyOpen |
	wasAlreadyOpen := true.
	validationGui := self registry guiFor: aDiagramController ifAbsentPut: [
			                 wasAlreadyOpen := false.
			                 self newForDiagramController: aDiagramController validator: aValidator ].
	wasAlreadyOpen ifTrue: [ validationGui runWithValidator: aValidator ].
	validationGui activate.
	^ validationGui
]

{ #category : 'instance creation' }
OPValidationResultsGUI class >> registry [

	^ OPValidationRegistry default
]

{ #category : 'windows' }
OPValidationResultsGUI >> activate [

	self withWindowDo: [ :aWindow | aWindow window ifNotNil: [ :morph | morph activate ] ]
]

{ #category : 'accessing' }
OPValidationResultsGUI >> autoRefreshCheckBox [

	^ autoRefreshCheckBox
]

{ #category : 'actions' }
OPValidationResultsGUI >> clearHighlights [

	session ifNotNil: [ :activeSession | activeSession clearHighlights ]
]

{ #category : 'accessing' }
OPValidationResultsGUI >> clearHighlightsButton [

	^ clearHighlightsButton
]

{ #category : 'windows' }
OPValidationResultsGUI >> close [

	self withWindowDo: [ :aWindow | aWindow isOpen ifTrue: [ aWindow close ] ]
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> closed [

	| activeSession |
	OPDiagramTheme announcer unsubscribe: self.
	self class registry unregister: self.
	activeSession := session.
	session := nil.
	activeSession ifNotNil: [ activeSession close ].
	diagramController := nil
]

{ #category : 'layout' }
OPValidationResultsGUI >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 6;
				   add: severityFilter width: 95;
				   add: summaryLabel;
				   add: autoRefreshCheckBox expand: false;
				   add: rerunButton expand: false;
				   add: clearHighlightsButton expand: false;
				   yourself)
		  expand: false;
		  add: statusBannerLabel expand: false;
		  add: resultsTable;
		  add: documentationLink expand: false;
		  yourself
]

{ #category : 'accessing' }
OPValidationResultsGUI >> documentationLink [

	^ documentationLink
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> handleAutoRefreshChanged: aBoolean [

	updatingAutoRefreshCheckBox := true.
	[ autoRefreshCheckBox state = aBoolean ifFalse: [ autoRefreshCheckBox state: aBoolean ] ] ensure: [
		updatingAutoRefreshCheckBox := false ].
	self updateStatusBanner
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> handleAutoRefreshToggled: aBoolean [

	(session isNil or: [ updatingAutoRefreshCheckBox ]) ifTrue: [ ^ self ].
	session autoRefreshEnabled: aBoolean
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> handleHighlightsCleared [

	updatingTableSelection := true.
	[ resultsTable unselectAll ] ensure: [ updatingTableSelection := false ]
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> handleResultsUpdated: aValidationResults [

	| needsDocColumn previousMessage |
	previousMessage := resultsTable selectedItem.
	needsDocColumn := aValidationResults messages anySatisfy: [ :eachMessage | eachMessage documentationReference isNotEmpty ].
	needsDocColumn = hasDocumentationColumn ifFalse: [ self rebuildTableColumnsWithDocumentation: needsDocColumn ].
	self
		updateWindowTitle;
		updateSummaryLabelFor: aValidationResults;
		updateStatusBanner;
		refreshTableItemsPreservingSelection: previousMessage
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> handleSessionClosed [

	session ifNil: [ ^ self ].
	self isOpen ifTrue: [ self close ]
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> handleTableSelectionChanged: aSelection [

	| selectedMessage |
	(session isNil or: [ updatingTableSelection ]) ifTrue: [ ^ self ].
	selectedMessage := aSelection selectedItem.
	session selectObject: (selectedMessage ifNotNil: [ :message | message objectReference ])
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> handleVisibilityChanged [

	resultsTable refresh
]

{ #category : 'initialization' }
OPValidationResultsGUI >> initializePresenters [

	super initializePresenters.
	hasDocumentationColumn := false.
	updatingAutoRefreshCheckBox := false.
	updatingTableSelection := false.
	severityFilter := self newDropList
		                  items: #( 'All' 'Error' 'Warning' 'Info' );
		                  selectItem: 'All';
		                  whenSelectedItemChangedDo: [ :selectedSeverity | self refreshTableItems ];
		                  yourself.
	summaryLabel := self newLabel.
	autoRefreshCheckBox := self newCheckBox
		                       label: 'Auto-refresh';
		                       state: true;
		                       whenChangedDo: [ :isChecked | self handleAutoRefreshToggled: isChecked ];
		                       yourself.
	rerunButton := self newButton
		               label: 'Re-run';
		               icon: (self iconNamed: #smallUpdate);
		               action: [ session ifNotNil: [ :activeSession | activeSession run ] ];
		               yourself.
	clearHighlightsButton := self newButton
		                         label: 'Clear highlights';
		                         action: [ self clearHighlights ];
		                         yourself.
	statusBannerLabel := self newLabel
		                     hide;
		                     yourself.
	resultsTable := self newTable
		                beResizable;
		                whenSelectionChangedDo: [ :selection | self handleTableSelectionChanged: selection ];
		                yourself.
	self rebuildTableColumnsWithDocumentation: false.
	documentationLink := self newLink
		                     hide;
		                     yourself
]

{ #category : 'initialization' }
OPValidationResultsGUI >> initializeWindow: aWindow [

	super initializeWindow: aWindow.
	OPDiagramTheme announcer unsubscribe: self.
	OPDiagramTheme announcer weak when: OPThemeChanged send: #refreshTheme to: self.
	aWindow
		initialExtent: 760 @ 420;
		title: self windowTitle;
		whenClosedDo: [ self closed ]
]

{ #category : 'windows' }
OPValidationResultsGUI >> isOpen [

	^ self hasWindow and: [ self window isOpen ]
]

{ #category : 'accessing' }
OPValidationResultsGUI >> objectDisplayNameFor: aValidationMessage [

	| baseName |
	baseName := aValidationMessage objectDisplayName.
	(session isNotNil and: [ session isObjectOffDiagram: aValidationMessage objectReference ]) ifTrue: [
		^ baseName , ' (off-diagram)' ].
	^ baseName
]

{ #category : 'showing' }
OPValidationResultsGUI >> open [

	self isOpen ifTrue: [ ^ self takeKeyboardFocus ].
	super open
]

{ #category : 'initialization' }
OPValidationResultsGUI >> openWithDiagramController: aDiagramController validator: aValidator [

	diagramController := aDiagramController.
	session := OPValidationSession diagramController: aDiagramController validator: aValidator.
	session
		onResultsUpdated: [ :newResults | self handleResultsUpdated: newResults ];
		onResultsPruned: [ :prunedResults | self handleResultsUpdated: prunedResults ];
		onStaleStateChanged: [ :isStale | self updateStatusBanner ];
		onAutoRefreshChanged: [ :isEnabled | self handleAutoRefreshChanged: isEnabled ];
		onVisibilityChanged: [ self handleVisibilityChanged ];
		onHighlightsCleared: [ self handleHighlightsCleared ];
		onClosed: [ self handleSessionClosed ];
		start.
	self updateDocumentationLink.
	session run.
	self open
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> rebuildTableColumnsWithDocumentation: aBoolean [

	| columns |
	hasDocumentationColumn := aBoolean.
	columns := OrderedCollection withAll: {
			           ((SpStringTableColumn title: 'Severity' evaluated: #severity)
				            width: 70;
				            yourself).
			           (SpStringTableColumn title: 'Object' evaluated: [ :eachMessage | self objectDisplayNameFor: eachMessage ]).
			           (SpStringTableColumn title: 'Reason' evaluated: #messageText) }.
	aBoolean ifTrue: [
		columns add: (SpLinkTableColumn title: 'Documentation' evaluated: #documentationReference url: #documentationReference) ].
	resultsTable columns: columns
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> refreshTableItems [

	self refreshTableItemsPreservingSelection: resultsTable selectedItem
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> refreshTableItemsPreservingSelection: aPreviousMessage [

	| activeResults selectedSeverity filteredMessages |
	session ifNil: [ ^ self ].
	activeResults := session results.
	selectedSeverity := severityFilter selectedItem.
	filteredMessages := (selectedSeverity isNil or: [ selectedSeverity = 'All' ])
		                    ifTrue: [ activeResults messages ]
		                    ifFalse: [ activeResults messagesWithSeverity: selectedSeverity ].
	updatingTableSelection := true.
	[
		resultsTable items: filteredMessages.
		self restoreTableSelectionFrom: filteredMessages previousMessage: aPreviousMessage ] ensure: [ updatingTableSelection := false ]
]

{ #category : 'updating' }
OPValidationResultsGUI >> refreshTheme [

	rerunButton icon: (self iconNamed: #smallUpdate).
	resultsTable refresh
]

{ #category : 'accessing' }
OPValidationResultsGUI >> rerunButton [

	^ rerunButton
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> restoreTableSelectionFrom: filteredMessages previousMessage: aPreviousMessage [

	| targetObject |
	targetObject := session selectedObject.
	targetObject ifNil: [
			resultsTable unselectAll.
			^ self ].
	(aPreviousMessage isNotNil and: [ filteredMessages includes: aPreviousMessage ]) ifTrue: [
			resultsTable selectItem: aPreviousMessage.
			^ self ].
	filteredMessages
		detect: [ :eachMessage | eachMessage objectReference = targetObject ]
		ifFound: [ :matchingMessage | resultsTable selectItem: matchingMessage ]
		ifNone: [ resultsTable unselectAll ]
]

{ #category : 'accessing' }
OPValidationResultsGUI >> resultsTable [

	^ resultsTable
]

{ #category : 'actions' }
OPValidationResultsGUI >> runWithValidator: aValidator [

	session validator: aValidator.
	self updateWindowTitle.
	self updateDocumentationLink.
	session run
]

{ #category : 'accessing' }
OPValidationResultsGUI >> session [

	^ session
]

{ #category : 'accessing' }
OPValidationResultsGUI >> severityFilter [

	^ severityFilter
]

{ #category : 'accessing' }
OPValidationResultsGUI >> statusBannerLabel [

	^ statusBannerLabel
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> statusBannerText [

	session ifNil: [ ^ '' ].
	session isStale ifTrue: [
			session autoRefreshEnabled ifTrue: [ ^ 'Model changed — refreshing...' ].
			session autoRefreshPausedReason ifNotNil: [ :reason | ^ reason , ' — model changed, click Re-run' ].
			^ 'Model changed — results may be outdated' ].
	session autoRefreshPausedReason ifNotNil: [ :reason | ^ reason , ' — click Re-run to update' ].
	^ ''
]

{ #category : 'accessing' }
OPValidationResultsGUI >> summaryLabel [

	^ summaryLabel
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> updateDocumentationLink [

	| docUrl |
	docUrl := session validator documentationUrl.
	docUrl isEmpty
		ifTrue: [ documentationLink hide ]
		ifFalse: [
				documentationLink
					label: 'Validation rules documentation';
					url: docUrl;
					show ]
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> updateStatusBanner [

	| bannerText |
	bannerText := self statusBannerText.
	bannerText isEmpty
		ifTrue: [
				statusBannerLabel
					label: '';
					hide ]
		ifFalse: [
				statusBannerLabel
					label: bannerText;
					show ]
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> updateSummaryLabelFor: aValidationResults [

	| totalCount errorCount warningCount infoCount |
	totalCount := aValidationResults size.
	totalCount = 0 ifTrue: [
			summaryLabel label: 'No validation issues found.'.
			^ self ].
	errorCount := aValidationResults errors size.
	warningCount := aValidationResults warnings size.
	infoCount := aValidationResults infos size.
	summaryLabel label: (String streamContents: [ :stream |
				 stream print: totalCount.
				 stream << (totalCount = 1
					  ifTrue: [ ' message (' ]
					  ifFalse: [ ' messages (' ]).
				 self
					 writeSeverityCount: errorCount
					 singular: 'error'
					 plural: 'errors'
					 on: stream;
					 writeSeveritySeparatorOn: stream;
					 writeSeverityCount: warningCount
					 singular: 'warning'
					 plural: 'warnings'
					 on: stream;
					 writeSeveritySeparatorOn: stream;
					 writeSeverityCount: infoCount
					 singular: 'info'
					 plural: 'info'
					 on: stream.
				 stream << ')' ])
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> updateWindowTitle [

	self withWindowDo: [ :aWindow | aWindow title: self windowTitle ]
]

{ #category : 'accessing' }
OPValidationResultsGUI >> windowTitle [

	| baseTitle modelName |
	session ifNil: [ ^ 'Validation Results' ].
	baseTitle := session validator title.
	modelName := diagramController model name ifNil: [ '' ].
	modelName isEmpty ifTrue: [ ^ baseTitle ].
	^ String streamContents: [ :stream |
			  stream << baseTitle.
			  stream << ' - '.
			  stream << modelName ]
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> writeSeverityCount: anInteger singular: aSingularString plural: aPluralString on: aStream [

	aStream print: anInteger.
	aStream << ' '.
	aStream << (anInteger = 1
		 ifTrue: [ aSingularString ]
		 ifFalse: [ aPluralString ])
]

{ #category : 'private - updating' }
OPValidationResultsGUI >> writeSeveritySeparatorOn: aStream [

	aStream << ', '
]
