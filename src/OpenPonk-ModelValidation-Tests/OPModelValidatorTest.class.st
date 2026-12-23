"
Unit tests verifying hierarchy-based rule discovery, category and settings filtering, element and model-level execution, and custom model context hooks.
"
Class {
	#name : 'OPModelValidatorTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ModelValidation-Tests-Validators',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Validators'
}

{ #category : 'running' }
OPModelValidatorTest >> setUp [

	super setUp.
	OPValidationSettings resetDefault
]

{ #category : 'running' }
OPModelValidatorTest >> tearDown [

	OPValidationSettings resetDefault.
	super tearDown
]

{ #category : 'tests' }
OPModelValidatorTest >> testAllRulesDiscoversOnlyConcreteRulesSortedByName [

	| validator |
	validator := OPTestModelValidator new.

	self assert: validator allRules equals: {
			OPTestErrorValidationRule.
			OPTestModelRootValidationRule.
			OPTestWarningValidationRule }
]

{ #category : 'tests' }
OPModelValidatorTest >> testCategoryFilteringLimitsDiscoveredRules [

	| verificationValidator antipatternValidator |
	verificationValidator := OPTestModelValidator forCategory: #verification.
	antipatternValidator := OPTestModelValidator forCategory: #antipattern.

	self assert: verificationValidator ruleCategory equals: #verification.
	self assert: antipatternValidator ruleCategory equals: #antipattern.
	self assert: verificationValidator allRules equals: {
			OPTestErrorValidationRule.
			OPTestModelRootValidationRule }.
	self assert: antipatternValidator allRules equals: { OPTestWarningValidationRule }
]

{ #category : 'tests' }
OPModelValidatorTest >> testDisabledRulesAreSkippedUsingInjectedSettings [

	| model invalidElement settings validator results |
	model := OPTestValidationModel new.
	invalidElement := model addElement: (OPTestValidationElement new
			                   name: '';
			                   isValid: false;
			                   yourself).
	settings := OPValidationSettings new.
	settings disableRule: OPTestErrorValidationRule.
	validator := OPTestModelValidator new
		             settings: settings;
		             yourself.

	results := validator validate: model.

	self deny: results hasErrors description: 'Disabled error rule should not produce errors'.
	self assert: results warnings size equals: 1.
	self assert: results warnings first objectReference identicalTo: invalidElement
]

{ #category : 'tests' }
OPModelValidatorTest >> testLiveObjectsIncludesRootOnlyWhenValidatesModelRootIsEnabled [

	| model firstElement secondElement validator liveWithRoot liveWithoutRoot |
	model := OPTestValidationModel new.
	firstElement := model addElement: (OPTestValidationElement new name: 'First').
	secondElement := model addElement: (OPTestValidationElement new name: 'Second').
	validator := OPTestModelValidator new.

	liveWithRoot := validator liveObjectsIn: model.
	self assertCollection: liveWithRoot hasSameElements: {
			model.
			firstElement.
			secondElement }.

	validator validatesModelRoot: false.
	liveWithoutRoot := validator liveObjectsIn: model.
	self assertCollection: liveWithoutRoot hasSameElements: {
			firstElement.
			secondElement }
]

{ #category : 'tests' }
OPModelValidatorTest >> testModelRootIsNotValidatedTwiceWhenIncludedInValidatedObjects [

	| model validator results |
	model := OPTestValidationModel new.
	model addElement: model.
	validator := OPTestModelValidator new.

	results := validator validate: model.

	self assertEmpty: results messages
]

{ #category : 'tests' }
OPModelValidatorTest >> testValidatesBothElementsAndModelRootWithoutDuplicates [

	| emptyModel validator results |
	emptyModel := OPTestValidationModel new.
	validator := OPTestModelValidator new.

	results := validator validate: emptyModel.

	self assert: results infos size equals: 1.
	self assert: results infos first objectReference identicalTo: emptyModel.
	self assert: results infos first messageText equals: 'Model contains no elements'.

	validator validatesModelRoot: false.
	self assertEmpty: (validator validate: emptyModel) messages
]

{ #category : 'tests' }
OPModelValidatorTest >> testValidatorMetadataDefaults [

	| validator |
	validator := OPTestModelValidator new.

	self assert: validator title equals: 'Test Model Validation'.
	self assert: validator documentationUrl equals: 'https://example.org/validation-docs'.
	self assert: (validator modelContextFor: 'root') equals: 'root'.
	validator customContext: 'custom'.
	self assert: (validator modelContextFor: 'root') equals: 'custom'
]
