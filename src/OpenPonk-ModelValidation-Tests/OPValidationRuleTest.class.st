"
Unit tests verifying the base validation rule contract, target matching, message builders, and settings toggling.
"
Class {
	#name : 'OPValidationRuleTest',
	#superclass : 'OPAbstractValidationRuleTest',
	#category : 'OpenPonk-ModelValidation-Tests-Rules',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPValidationRuleTest >> ruleClass [

	^ OPTestErrorValidationRule
]

{ #category : 'tests' }
OPValidationRuleTest >> testBaseRuleDefaults [

	self assert: OPValidationRule isAbstract description: 'Base OPValidationRule must be abstract'.
	self assert: OPValidationRule targetClass isNil description: 'Base OPValidationRule has no targetClass'.
	self deny: (OPValidationRule canValidate: Object new) description: 'Rule without targetClass matches nothing'.
	self assert: OPValidationRule ruleCategory equals: #default.
	self assert: OPValidationRule ruleName equals: #OPValidationRule.
	self denyEmpty: OPValidationRule ruleDescription.
	self assert: OPValidationRule documentationUrl equals: ''
]

{ #category : 'tests' }
OPValidationRuleTest >> testMessageBuildersAndLazyDocumentationUrl [

	| rule element error warning explicitWarning info |
	rule := OPTestWarningValidationRule new.
	element := OPTestValidationElement new name: ''.
	error := rule errorFor: element text: 'E' documentationReference: 'https://example.org/custom'.
	warning := rule warningFor: element text: 'W'.
	explicitWarning := rule warningFor: element text: 'W2' documentationReference: 'https://example.org/w2'.
	info := rule infoFor: element text: 'I' documentationReference: 'https://example.org/info'.

	self assert: error severity equals: 'Error'.
	self assert: error documentationReference equals: 'https://example.org/custom'.
	self assert: warning severity equals: 'Warning'.
	self assert: warning documentationReference equals: 'https://example.org/rules/warning'.
	self assert: explicitWarning documentationReference equals: 'https://example.org/w2'.
	self assert: info severity equals: 'Info'.
	self assert: info documentationReference equals: 'https://example.org/info'
]

{ #category : 'tests' }
OPValidationRuleTest >> testValidateMatchingObjectReportsDiagnostics [

	| element messages |
	element := OPTestValidationElement new
		           name: 'BrokenNode';
		           isValid: false;
		           yourself.
	messages := OPTestErrorValidationRule validate: element inModel: nil.

	self assert: messages size equals: 1.
	self assert: messages first isError description: 'Invalid element should yield an error message'.
	self assert: messages first objectReference identicalTo: element.
	self assert: messages first messageText equals: 'BrokenNode is invalid'
]
