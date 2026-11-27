"
Informational validation diagnostic reporting a non-critical observation about a modeled element.
"
Class {
	#name : 'OPValidationInfo',
	#superclass : 'OPValidationMessage',
	#category : 'OpenPonk-ModelValidation-Messages',
	#package : 'OpenPonk-ModelValidation',
	#tag : 'Messages'
}

{ #category : 'accessing' }
OPValidationInfo >> isInfo [

	^ true
]

{ #category : 'accessing' }
OPValidationInfo >> severity [

	^ 'Info'
]

{ #category : 'accessing' }
OPValidationInfo >> severityOrder [

	^ 3
]
