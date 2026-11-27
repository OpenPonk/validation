"
Unit tests verifying per-rule enabled state management, reset behavior, and Pharo system settings builder registration.
"
Class {
	#name : 'OPValidationSettingsTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ModelValidation-Tests-Settings',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Settings'
}

{ #category : 'running' }
OPValidationSettingsTest >> tearDown [

	OPValidationSettings resetDefault.
	super tearDown
]

{ #category : 'tests' }
OPValidationSettingsTest >> testAddSettingsForRegistersConcreteRulesSortedByRuleName [

	| builder declarations labels warningDeclaration |
	builder := SettingTreeBuilder new.
	(builder group: #testValidationGroup) label: 'Test Validation'.
	OPValidationSettings
		addSettingsFor: {
				OPTestValidationRule.
				OPTestWarningValidationRule.
				OPTestErrorValidationRule }
		to: builder
		inGroup: #testValidationGroup.

	declarations := builder nodeList
		                select: [ :eachNode | eachNode parentName = #testValidationGroup ]
		                thenCollect: #settingDeclaration.
	labels := declarations collect: #label.
	self assert: labels asArray equals: #( 'Element validity' 'OPTestWarningValidationRule' ).

	warningDeclaration := declarations detect: [ :eachDeclaration | eachDeclaration target = OPTestWarningValidationRule ].
	self assert: warningDeclaration getSelector equals: #isEnabled.
	self assert: warningDeclaration setSelector equals: #isEnabled:.
	self
		assert: (warningDeclaration description includesSubstring: 'https://example.org/rules/warning')
		description: 'Setting description should include rule documentation URL when present'
]

{ #category : 'tests' }
OPValidationSettingsTest >> testDefaultSingletonAndReset [

	| initialSettings customSettings |
	initialSettings := OPValidationSettings default.
	self assert: OPValidationSettings default identicalTo: initialSettings.

	customSettings := OPValidationSettings new.
	OPValidationSettings setDefault: customSettings.
	self assert: OPValidationSettings default identicalTo: customSettings.

	OPValidationSettings resetDefault.
	self deny: OPValidationSettings default identicalTo: customSettings
]

{ #category : 'tests' }
OPValidationSettingsTest >> testDescriptionFallbackWhenRuleHasNoDescription [

	self
		assert: (OPValidationSettings descriptionFor: OPTestEmptyDescriptionValidationRule)
		equals: 'Enable or disable this validation rule.'
]

{ #category : 'tests' }
OPValidationSettingsTest >> testEnableDisableAndResetRuleStates [

	| settings |
	settings := OPValidationSettings new.

	self assert: (settings isRuleEnabled: OPTestErrorValidationRule) description: 'Unconfigured rule should default to enabled'.
	settings disableRule: OPTestErrorValidationRule.
	self deny: (settings isRuleEnabled: OPTestErrorValidationRule) description: 'Disabled rule should report false'.
	settings enableRule: OPTestErrorValidationRule.
	self assert: (settings isRuleEnabled: OPTestErrorValidationRule) description: 'Re-enabled rule should report true'.
	settings setRule: OPTestErrorValidationRule enabled: false.
	settings reset.
	self assert: (settings isRuleEnabled: OPTestErrorValidationRule) description: 'Reset should restore rule default enabled state'
]
