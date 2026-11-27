"
Abstract base class for declarative model validation rules. Subclasses specify a target domain class, optional category, human-readable name, and validation logic returning validation messages or results. Rules evaluate against a target object and a model context without depending on diagram or UI layers.
"
Class {
	#name : 'OPValidationRule',
	#superclass : 'Object',
	#category : 'OpenPonk-ModelValidation-Rules',
	#package : 'OpenPonk-ModelValidation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPValidationRule class >> canValidate: anObject [

	^ self targetClass ifNil: [ false ] ifNotNil: [ :expectedClass | anObject isKindOf: expectedClass ]
]

{ #category : 'accessing' }
OPValidationRule class >> documentationUrl [

	^ ''
]

{ #category : 'testing' }
OPValidationRule class >> isAbstract [

	^ self == OPValidationRule
]

{ #category : 'accessing' }
OPValidationRule class >> isEnabled [

	^ OPValidationSettings default isRuleEnabled: self
]

{ #category : 'accessing' }
OPValidationRule class >> isEnabled: aBoolean [

	OPValidationSettings default setRule: self enabled: aBoolean
]

{ #category : 'accessing' }
OPValidationRule class >> ruleCategory [

	^ #default
]

{ #category : 'accessing' }
OPValidationRule class >> ruleDescription [

	^ self comment trimBoth
]

{ #category : 'accessing' }
OPValidationRule class >> ruleName [

	^ self name
]

{ #category : 'accessing' }
OPValidationRule class >> targetClass [

	^ nil
]

{ #category : 'accessing' }
OPValidationRule class >> validate: anObject inModel: aModelContext [

	(self canValidate: anObject) ifFalse: [ ^ #(  ) ].
	^ self new validateObject: anObject inModel: aModelContext
]

{ #category : 'validating' }
OPValidationRule >> defaultDocumentationReferenceFor: anObject [

	^ self class documentationUrl
]

{ #category : 'validating' }
OPValidationRule >> errorFor: anObject text: aString [

	^ OPValidationError for: anObject rule: self text: aString
]

{ #category : 'validating' }
OPValidationRule >> errorFor: anObject text: aString documentationReference: aUrlOrNil [

	^ OPValidationError
		  for: anObject
		  rule: self
		  text: aString
		  documentationReference: aUrlOrNil
]

{ #category : 'validating' }
OPValidationRule >> infoFor: anObject text: aString [

	^ OPValidationInfo for: anObject rule: self text: aString
]

{ #category : 'validating' }
OPValidationRule >> infoFor: anObject text: aString documentationReference: aUrlOrNil [

	^ OPValidationInfo
		  for: anObject
		  rule: self
		  text: aString
		  documentationReference: aUrlOrNil
]

{ #category : 'validating' }
OPValidationRule >> validateObject: anObject inModel: aModelContext [

	self subclassResponsibility
]

{ #category : 'validating' }
OPValidationRule >> warningFor: anObject text: aString [

	^ OPValidationWarning for: anObject rule: self text: aString
]

{ #category : 'validating' }
OPValidationRule >> warningFor: anObject text: aString documentationReference: aUrlOrNil [

	^ OPValidationWarning
		  for: anObject
		  rule: self
		  text: aString
		  documentationReference: aUrlOrNil
]
