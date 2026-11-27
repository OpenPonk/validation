"
Concrete antipattern-category test rule that reports a warning with a documentation URL when a fixture element has an empty name.
"
Class {
	#name : 'OPTestWarningValidationRule',
	#superclass : 'OPTestValidationRule',
	#category : 'OpenPonk-ModelValidation-Tests-Rules',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPTestWarningValidationRule class >> documentationUrl [

	^ 'https://example.org/rules/warning'
]

{ #category : 'accessing' }
OPTestWarningValidationRule class >> ruleCategory [

	^ #antipattern
]

{ #category : 'accessing' }
OPTestWarningValidationRule class >> targetClass [

	^ OPTestValidationElement
]

{ #category : 'validating' }
OPTestWarningValidationRule >> validateObject: anElement inModel: aModelContext [

	anElement name isNotEmpty ifTrue: [ ^ #(  ) ].
	^ { (self warningFor: anElement text: 'Element should be named') }
]
