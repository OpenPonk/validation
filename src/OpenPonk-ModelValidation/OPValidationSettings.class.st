"
Registry storing per-rule enabled states and providing reusable Pharo system settings registration for validation rule suites. Unconfigured rules default to enabled.
"
Class {
	#name : 'OPValidationSettings',
	#superclass : 'Object',
	#instVars : [
		'enabledStates'
	],
	#classInstVars : [
		'default'
	],
	#category : 'OpenPonk-ModelValidation-Settings',
	#package : 'OpenPonk-ModelValidation',
	#tag : 'Settings'
}

{ #category : 'settings' }
OPValidationSettings class >> addSettingsFor: aRuleClasses to: aBuilder inGroup: aGroupSymbol [

	| sortedRules |
	sortedRules := (aRuleClasses reject: #isAbstract) sorted: [ :first :second | first ruleName asString <= second ruleName asString ].
	sortedRules do: [ :eachRule |
			| settingName |
			settingName := (String streamContents: [ :stream |
					                stream << 'validationRule_'.
					                stream << eachRule name ]) asSymbol.
			(aBuilder setting: settingName)
				parent: aGroupSymbol;
				target: eachRule;
				getSelector: #isEnabled;
				setSelector: #isEnabled:;
				default: true;
				label: eachRule ruleName asString;
				description: (self descriptionFor: eachRule) ]
]

{ #category : 'accessing' }
OPValidationSettings class >> default [

	^ default ifNil: [ default := self new ]
]

{ #category : 'accessing' }
OPValidationSettings class >> descriptionFor: aRuleClass [

	| baseDescription docUrl |
	baseDescription := aRuleClass ruleDescription ifEmpty: [ 'Enable or disable this validation rule.' ].
	docUrl := aRuleClass documentationUrl.
	docUrl isEmpty ifTrue: [ ^ baseDescription ].
	^ String streamContents: [ :stream |
			  stream << baseDescription.
			  stream << ' Documentation: '.
			  stream << docUrl ]
]

{ #category : 'initialization' }
OPValidationSettings class >> resetDefault [

	default := nil
]

{ #category : 'accessing' }
OPValidationSettings class >> setDefault: aSettings [

	default := aSettings
]

{ #category : 'initialization' }
OPValidationSettings >> disableRule: aRuleClass [

	self setRule: aRuleClass enabled: false
]

{ #category : 'initialization' }
OPValidationSettings >> enableRule: aRuleClass [

	self setRule: aRuleClass enabled: true
]

{ #category : 'initialization' }
OPValidationSettings >> initialize [

	super initialize.
	enabledStates := Dictionary new
]

{ #category : 'initialization' }
OPValidationSettings >> isRuleEnabled: aRuleClass [

	^ enabledStates at: aRuleClass ifAbsent: [ true ]
]

{ #category : 'initialization' }
OPValidationSettings >> reset [

	enabledStates removeAll
]

{ #category : 'initialization' }
OPValidationSettings >> setRule: aRuleClass enabled: aBoolean [

	enabledStates at: aRuleClass put: aBoolean
]
