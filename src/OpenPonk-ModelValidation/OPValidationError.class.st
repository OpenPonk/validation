"
Error-severity validation diagnostic indicating a violation of a mandatory modeling rule.
"
Class {
	#name : 'OPValidationError',
	#superclass : 'OPValidationMessage',
	#category : 'OpenPonk-ModelValidation-Messages',
	#package : 'OpenPonk-ModelValidation',
	#tag : 'Messages'
}

{ #category : 'accessing' }
OPValidationError >> isError [

	^ true
]

{ #category : 'accessing' }
OPValidationError >> severity [

	^ 'Error'
]

{ #category : 'accessing' }
OPValidationError >> severityOrder [

	^ 1
]
