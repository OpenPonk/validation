"
Warning-severity validation diagnostic indicating a recommended guideline or potential modeling issue.
"
Class {
	#name : 'OPValidationWarning',
	#superclass : 'OPValidationMessage',
	#category : 'OpenPonk-ModelValidation-Messages',
	#package : 'OpenPonk-ModelValidation',
	#tag : 'Messages'
}

{ #category : 'accessing' }
OPValidationWarning >> isWarning [

	^ true
]

{ #category : 'accessing' }
OPValidationWarning >> severity [

	^ 'Warning'
]

{ #category : 'accessing' }
OPValidationWarning >> severityOrder [

	^ 2
]
