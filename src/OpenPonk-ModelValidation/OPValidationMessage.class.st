"
Abstract value object representing a single validation diagnostic reported for a domain element by a rule. Stores the referenced element, originating rule, human-readable reason, and optional or lazily resolved documentation URL, with value equality based on severity class, target element, rule class, and message text.
"
Class {
	#name : 'OPValidationMessage',
	#superclass : 'Object',
	#instVars : [
		'objectReference',
		'rule',
		'messageText',
		'documentationReference'
	],
	#category : 'OpenPonk-ModelValidation-Messages',
	#package : 'OpenPonk-ModelValidation',
	#tag : 'Messages'
}

{ #category : 'instance creation' }
OPValidationMessage class >> for: anObject rule: aRule text: aString [

	^ self
		  for: anObject
		  rule: aRule
		  text: aString
		  documentationReference: nil
]

{ #category : 'instance creation' }
OPValidationMessage class >> for: anObject rule: aRule text: aString documentationReference: aUrlOrNil [

	^ self new
		  objectReference: anObject;
		  rule: aRule;
		  messageText: aString;
		  documentationReference: aUrlOrNil;
		  yourself
]

{ #category : 'comparing' }
OPValidationMessage >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ objectReference = anObject objectReference and: [
		  self ruleIdentity = anObject ruleIdentity and: [ messageText = anObject messageText ] ]
]

{ #category : 'accessing' }
OPValidationMessage >> documentationReference [

	documentationReference ifNil: [
			documentationReference := rule
				                          ifNil: [ '' ]
				                          ifNotNil: [ :activeRule | activeRule defaultDocumentationReferenceFor: objectReference ] ].
	^ documentationReference
]

{ #category : 'accessing' }
OPValidationMessage >> documentationReference: aStringOrNil [

	documentationReference := aStringOrNil
]

{ #category : 'comparing' }
OPValidationMessage >> hash [

	^ ((self class hash bitXor: objectReference hash) bitXor: self ruleIdentity hash) bitXor: messageText hash
]

{ #category : 'accessing' }
OPValidationMessage >> isError [

	^ false
]

{ #category : 'accessing' }
OPValidationMessage >> isInfo [

	^ false
]

{ #category : 'accessing' }
OPValidationMessage >> isWarning [

	^ false
]

{ #category : 'accessing' }
OPValidationMessage >> messageText [

	^ messageText
]

{ #category : 'accessing' }
OPValidationMessage >> messageText: aString [

	messageText := aString
]

{ #category : 'accessing' }
OPValidationMessage >> objectDisplayName [

	^ objectReference asString
]

{ #category : 'accessing' }
OPValidationMessage >> objectReference [

	^ objectReference
]

{ #category : 'accessing' }
OPValidationMessage >> objectReference: anObject [

	objectReference := anObject
]

{ #category : 'printing' }
OPValidationMessage >> printOn: aStream [

	aStream << self class name.
	aStream << '('.
	aStream << self objectDisplayName.
	aStream << ': '.
	aStream << messageText asString.
	aStream << ')'
]

{ #category : 'accessing' }
OPValidationMessage >> rule [

	^ rule
]

{ #category : 'accessing' }
OPValidationMessage >> rule: aValidationRule [

	rule := aValidationRule
]

{ #category : 'accessing' }
OPValidationMessage >> ruleIdentity [

	^ rule ifNotNil: [ :activeRule |
			  activeRule isBehavior
				  ifTrue: [ activeRule ]
				  ifFalse: [ activeRule class ] ]
]

{ #category : 'accessing' }
OPValidationMessage >> severity [

	self subclassResponsibility
]

{ #category : 'accessing' }
OPValidationMessage >> severityOrder [

	self subclassResponsibility
]
