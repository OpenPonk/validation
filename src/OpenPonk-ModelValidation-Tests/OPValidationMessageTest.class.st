"
Unit tests verifying validation message severities, value equality, hashing, display formatting, and lazy or explicit documentation references.
"
Class {
	#name : 'OPValidationMessageTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ModelValidation-Tests-Messages',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Messages'
}

{ #category : 'tests' }
OPValidationMessageTest >> testErrorMessageProperties [

	| element rule message |
	element := OPTestValidationElement new name: 'Task A'.
	rule := OPTestValidationRule basicNew.
	message := OPValidationError for: element rule: rule text: 'Missing incoming flow'.

	self assert: message objectReference identicalTo: element.
	self assert: message rule identicalTo: rule.
	self assert: message messageText equals: 'Missing incoming flow'.
	self assert: message severity equals: 'Error'.
	self assert: message severityOrder equals: 1.
	self assert: message isError description: 'Error message should answer true to isError'.
	self deny: message isWarning description: 'Error message should answer false to isWarning'.
	self deny: message isInfo description: 'Error message should answer false to isInfo'.
	self assert: message objectDisplayName equals: 'Task A'
]

{ #category : 'tests' }
OPValidationMessageTest >> testExplicitAndLazyDocumentationReference [

	| element explicitMessage nilRuleMessage |
	element := OPTestValidationElement new name: 'Node'.
	explicitMessage := OPValidationWarning
		                   for: element
		                   rule: nil
		                   text: 'Check docs'
		                   documentationReference: 'https://example.org/explicit'.
	nilRuleMessage := OPValidationWarning for: element rule: nil text: 'No rule'.

	self assert: explicitMessage documentationReference equals: 'https://example.org/explicit'.
	self assert: nilRuleMessage documentationReference equals: ''
]

{ #category : 'tests' }
OPValidationMessageTest >> testPrintOnIncludesSeverityAndText [

	| element message |
	element := OPTestValidationElement new name: 'Start'.
	message := OPValidationError for: element rule: nil text: 'Invalid start'.

	self assert: message printString equals: 'OPValidationError(Start: Invalid start)'
]

{ #category : 'tests' }
OPValidationMessageTest >> testValueEqualityAndHash [

	| element message1 message2 classRuleMessage differentText differentSeverity |
	element := OPTestValidationElement new name: 'ClassA'.
	message1 := OPValidationError for: element rule: OPTestValidationRule basicNew text: 'Duplicate'.
	message2 := OPValidationError for: element rule: OPTestValidationRule basicNew text: 'Duplicate'.
	classRuleMessage := OPValidationError for: element rule: OPTestValidationRule text: 'Duplicate'.
	differentText := OPValidationError for: element rule: OPTestValidationRule basicNew text: 'Other'.
	differentSeverity := OPValidationWarning for: element rule: OPTestValidationRule basicNew text: 'Duplicate'.

	self assert: message1 equals: message1.
	self assert: message1 equals: message2.
	self assert: message1 equals: classRuleMessage.
	self assert: message1 hash equals: message2 hash.
	self deny: message1 equals: differentText.
	self deny: message1 equals: differentSeverity.
	self deny: message1 equals: 'not a message'
]

{ #category : 'tests' }
OPValidationMessageTest >> testWarningAndInfoSeverities [

	| element warning info |
	element := OPTestValidationElement new name: 'Task B'.
	warning := OPValidationWarning for: element rule: nil text: 'Warn'.
	info := OPValidationInfo for: element rule: nil text: 'Info'.

	self assert: warning severity equals: 'Warning'.
	self assert: warning severityOrder equals: 2.
	self assert: warning isWarning description: 'Warning message should answer true to isWarning'.
	self deny: warning isError description: 'Warning message should answer false to isError'.
	self deny: warning isInfo description: 'Warning message should answer false to isInfo'.

	self assert: info severity equals: 'Info'.
	self assert: info severityOrder equals: 3.
	self assert: info isInfo description: 'Info message should answer true to isInfo'.
	self deny: info isError description: 'Info message should answer false to isError'.
	self deny: info isWarning description: 'Info message should answer false to isWarning'
]
