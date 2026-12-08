"
Unit tests verifying Commander preparation and execution of base validation and highlight removal model commands.
"
Class {
	#name : 'OPValidationCommandsTest',
	#superclass : 'TestCase',
	#instVars : [
		'rootModel',
		'firstEntity',
		'diagramController',
		'openWindowsBefore'
	],
	#category : 'OpenPonk-Validation-Tests-Commands',
	#package : 'OpenPonk-Validation-Tests',
	#tag : 'Commands'
}

{ #category : 'running' }
OPValidationCommandsTest >> setUp [

	| project diagram projectController plugin editor |
	super setUp.
	openWindowsBefore := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet.
	OPValidationSettings resetDefault.
	OPValidationRegistry resetDefault.
	OPPluginRegistry setDefault: (OPPluginRegistry new
			 add: OPTestPlugin new;
			 yourself).
	rootModel := OPTestContainerModel new name: 'Commands Root'.
	firstEntity := OPTestEntityModel new name: 'ErrorEntity'.
	rootModel add: firstEntity.
	project := OPProject named: 'Validation Commands Test'.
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
	diagramController showInDiagramModel: firstEntity
]

{ #category : 'running' }
OPValidationCommandsTest >> tearDown [

	OPValidationRegistry default closeAll.
	OPValidationRegistry resetDefault.
	OPValidationSettings resetDefault.
	self currentWorld submorphs
		select: [ :eachMorph | eachMorph isSystemWindow and: [ (openWindowsBefore includes: eachMorph) not ] ]
		thenDo: [ :eachWindow | eachWindow delete ].
	OPPluginRegistry resetDefault.
	diagramController := nil.
	firstEntity := nil.
	rootModel := nil.
	openWindowsBefore := nil.
	super tearDown
]

{ #category : 'tests' }
OPValidationCommandsTest >> testAbstractBaseCommandsAreNotExecutable [

	self assert: OPValidateModelCommand isAbstract description: 'Base OPValidateModelCommand must be abstract'.
	self
		assert: OPRemoveValidationHighlightsCommand isAbstract
		description: 'Base OPRemoveValidationHighlightsCommand must be abstract'.
	self
		deny: (OPValidateModelCommand canBeExecutedInContext: diagramController editor)
		description: 'Abstract validate command must not activate in editor'.
	self
		deny: (OPRemoveValidationHighlightsCommand canBeExecutedInContext: diagramController editor)
		description: 'Abstract remove highlights command must not activate in editor'
]

{ #category : 'tests' }
OPValidationCommandsTest >> testConcreteCommandsAreExecutableOnlyInTheirPluginEditor [

	| ownPluginContext otherPluginContext |
	ownPluginContext := CmdSimpleToolContext for: (OPEditor on: OPTestPlugin new).
	otherPluginContext := CmdSimpleToolContext for: (OPEditor on: OPTestSecondaryPlugin new).
	{
		OPTestValidateModelCommand.
		OPTestRemoveValidationHighlightsCommand } do: [ :eachCommandClass |
			self
				assert: (eachCommandClass canBeExecutedInContext: ownPluginContext)
				description: [ '{1} must be executable in an editor of its own plugin' format: { eachCommandClass name } ].
			self
				deny: (eachCommandClass canBeExecutedInContext: otherPluginContext)
				description: [ '{1} must not be executable in an editor of another plugin' format: { eachCommandClass name } ] ]
]

{ #category : 'tests' }
OPValidationCommandsTest >> testValidateAndRemoveHighlightsCommandsExecuteThroughCommanderContract [

	| editor context validateCommand removeCommand firstShape |
	editor := diagramController editor.
	editor instVarNamed: #diagramController put: diagramController.
	context := CmdSimpleToolContext for: editor.
	firstShape := (diagramController controllerForModel: firstEntity) roassalShape.
	firstShape borderColor: Color black.

	validateCommand := OPTestValidateModelCommand new.
	self assert: validateCommand defaultMenuItemName equals: 'Validate model'.
	validateCommand
		readParametersFromContext: context;
		prepareFullExecutionInContext: context;
		execute.

	self assert: OPValidationRegistry default openGuis size equals: 1.
	self assert: firstShape borderColor equals: OPDiagramTheme current errorColor.

	removeCommand := OPTestRemoveValidationHighlightsCommand new.
	self assert: removeCommand defaultMenuItemName equals: 'Remove highlights'.
	removeCommand
		readParametersFromContext: context;
		prepareFullExecutionInContext: context;
		execute.

	self assert: firstShape borderColor equals: Color black
]
