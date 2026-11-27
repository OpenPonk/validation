"
Unit tests verifying single-window registration, closed-window pruning, highlight clearing, and mass closure in the validation registry.
"
Class {
	#name : 'OPValidationRegistryTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-Validation-Tests-Validation',
	#package : 'OpenPonk-Validation-Tests',
	#tag : 'Validation'
}

{ #category : 'running' }
OPValidationRegistryTest >> tearDown [

	OPValidationRegistry resetDefault.
	super tearDown
]

{ #category : 'tests' }
OPValidationRegistryTest >> testClearHighlightsForDelegatesToRegisteredGui [

	| registry controller gui cleared |
	registry := OPValidationRegistry new.
	controller := Object new.
	cleared := false.
	gui := Mock new.
	gui stub isOpen willReturn: true.
	gui stub clearHighlights will: [ cleared := true ].

	registry clearHighlightsFor: controller.
	self deny: cleared description: 'Clearing unknown controller should be a no-op'.

	registry register: gui for: controller.
	registry clearHighlightsFor: controller.
	self assert: cleared description: 'Registry should delegate highlight clearing to active GUI'
]

{ #category : 'tests' }
OPValidationRegistryTest >> testCloseAllClosesOpenGuisAndClearsRegistry [

	| registry firstController secondController openGui closedGui openClosed closedClosed |
	registry := OPValidationRegistry new.
	firstController := Object new.
	secondController := Object new.
	openClosed := false.
	closedClosed := false.
	openGui := Mock new.
	openGui stub isOpen willReturn: true.
	openGui stub close will: [ openClosed := true ].
	closedGui := Mock new.
	closedGui stub isOpen willReturn: false.
	closedGui stub close will: [ closedClosed := true ].

	registry
		register: openGui for: firstController;
		register: closedGui for: secondController.
	registry closeAll.

	self assert: openClosed description: 'Open GUI must be closed by closeAll'.
	self deny: closedClosed description: 'Already closed GUI should not be closed again'.
	self assertEmpty: registry openGuis
]

{ #category : 'tests' }
OPValidationRegistryTest >> testDefaultSingletonAndReset [

	| initialRegistry customRegistry |
	initialRegistry := OPValidationRegistry default.
	self assert: OPValidationRegistry default identicalTo: initialRegistry.

	customRegistry := OPValidationRegistry new.
	OPValidationRegistry setDefault: customRegistry.
	self assert: OPValidationRegistry default identicalTo: customRegistry.

	OPValidationRegistry resetDefault.
	self deny: OPValidationRegistry default identicalTo: customRegistry
]

{ #category : 'tests' }
OPValidationRegistryTest >> testPrunesClosedGuisOnLookupAndOpenGuis [

	| registry firstController secondController thirdController firstClosedGui secondClosedGui openGui |
	registry := OPValidationRegistry new.
	firstController := Object new.
	secondController := Object new.
	thirdController := Object new.
	firstClosedGui := Mock new.
	firstClosedGui stub isOpen willReturn: false.
	secondClosedGui := Mock new.
	secondClosedGui stub isOpen willReturn: false.
	openGui := Mock new.
	openGui stub isOpen willReturn: true.

	registry
		register: firstClosedGui for: firstController;
		register: secondClosedGui for: secondController;
		register: openGui for: thirdController.

	self assert: (registry guiFor: firstController ifAbsent: [ #pruned ]) equals: #pruned.
	self assert: registry openGuis equals: { openGui }
]

{ #category : 'tests' }
OPValidationRegistryTest >> testRegisterLookupAndUnregister [

	| registry controller gui lookedUp |
	registry := OPValidationRegistry new.
	controller := Object new.
	gui := Mock new.
	gui stub isOpen willReturn: true.

	registry register: gui for: nil.
	self assertEmpty: registry openGuis.

	lookedUp := registry guiFor: controller ifAbsentPut: [ gui ].
	self assert: lookedUp identicalTo: gui.
	self assert: (registry guiFor: controller ifAbsent: [ nil ]) identicalTo: gui.
	self assert: registry openGuis equals: { gui }.

	registry unregister: gui.
	self assert: (registry guiFor: controller ifAbsent: [ #missing ]) equals: #missing.

	registry unregisterController: controller.
	registry register: gui for: controller.
	registry unregisterController: controller.
	self assertEmpty: registry openGuis
]
