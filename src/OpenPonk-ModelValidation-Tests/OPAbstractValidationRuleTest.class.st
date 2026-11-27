"
Abstract reusable contract test suite verifying that concrete validation rules satisfy the base rule protocol, target filtering, and settings integration.
"
Class {
	#name : 'OPAbstractValidationRuleTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ModelValidation-Tests-Rules',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Rules'
}

{ #category : 'testing' }
OPAbstractValidationRuleTest class >> isAbstract [

	^ self == OPAbstractValidationRuleTest
]

{ #category : 'running' }
OPAbstractValidationRuleTest >> ruleClass [

	^ self subclassResponsibility
]

{ #category : 'running' }
OPAbstractValidationRuleTest >> tearDown [

	OPValidationSettings resetDefault.
	super tearDown
]

{ #category : 'tests' }
OPAbstractValidationRuleTest >> testCanValidateReturnsFalseForUnrelatedObject [

	self deny: (self ruleClass canValidate: self unrelatedObject) description: 'Rule must not match an unrelated object'
]

{ #category : 'tests' }
OPAbstractValidationRuleTest >> testIsEnabledDefaultsToTrueAndToggles [

	self assert: self ruleClass isEnabled description: 'Rules should default to enabled'.
	self ruleClass isEnabled: false.
	self deny: self ruleClass isEnabled description: 'Rule should report disabled after disabling'.
	self ruleClass isEnabled: true.
	self assert: self ruleClass isEnabled description: 'Rule should report enabled after re-enabling'
]

{ #category : 'tests' }
OPAbstractValidationRuleTest >> testRuleNameIsNotEmpty [

	self denyEmpty: self ruleClass ruleName
]

{ #category : 'tests' }
OPAbstractValidationRuleTest >> testTargetClassIsDefined [

	self assert: self ruleClass targetClass isBehavior description: 'Concrete validation rule must define a targetClass behavior'
]

{ #category : 'tests' }
OPAbstractValidationRuleTest >> testValidateUnrelatedObjectReturnsEmpty [

	self assertEmpty: (self ruleClass validate: self unrelatedObject inModel: nil)
]

{ #category : 'running' }
OPAbstractValidationRuleTest >> unrelatedObject [

	^ Object new
]
