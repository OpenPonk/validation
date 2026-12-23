"
Abstract orchestrator that discovers concrete validation rules by class hierarchy, filters them by category and enabled settings, extracts validated elements and model context from a root model, and aggregates all diagnostics into a validation result set.
"
Class {
	#name : 'OPModelValidator',
	#superclass : 'Object',
	#instVars : [
		'ruleCategory',
		'settings'
	],
	#category : 'OpenPonk-ModelValidation-Validators',
	#package : 'OpenPonk-ModelValidation',
	#tag : 'Validators'
}

{ #category : 'instance creation' }
OPModelValidator class >> forCategory: aSymbol [

	^ self new
		  ruleCategory: aSymbol;
		  yourself
]

{ #category : 'accessing' }
OPModelValidator >> allRules [

	| rules |
	rules := self ruleBaseClass allSubclasses reject: #isAbstract.
	ruleCategory ifNotNil: [ :activeCategory | rules := rules select: [ :eachRule | eachRule ruleCategory = activeCategory ] ].
	^ (rules sorted: [ :first :second | first name <= second name ]) asArray
]

{ #category : 'accessing' }
OPModelValidator >> documentationUrl [

	^ ''
]

{ #category : 'accessing' }
OPModelValidator >> enabledRules [

	^ self allRules select: [ :eachRule | self settings isRuleEnabled: eachRule ]
]

{ #category : 'accessing' }
OPModelValidator >> liveObjectsIn: aModel [

	| liveObjects |
	liveObjects := IdentitySet withAll: (self validatedObjectsIn: aModel).
	self validatesModelRoot ifTrue: [ liveObjects add: aModel ].
	^ liveObjects
]

{ #category : 'accessing' }
OPModelValidator >> modelContextFor: aModel [

	^ aModel
]

{ #category : 'accessing' }
OPModelValidator >> ruleBaseClass [

	self subclassResponsibility
]

{ #category : 'accessing' }
OPModelValidator >> ruleCategory [

	^ ruleCategory
]

{ #category : 'accessing' }
OPModelValidator >> ruleCategory: aSymbolOrNil [

	ruleCategory := aSymbolOrNil
]

{ #category : 'accessing' }
OPModelValidator >> settings [

	^ settings ifNil: [ OPValidationSettings default ]
]

{ #category : 'accessing' }
OPModelValidator >> settings: aValidationSettings [

	settings := aValidationSettings
]

{ #category : 'accessing' }
OPModelValidator >> title [

	^ 'Validation Results'
]

{ #category : 'accessing' }
OPModelValidator >> validate: aModel [

	| activeRules validatedObjects modelContext results |
	activeRules := self enabledRules.
	validatedObjects := self validatedObjectsIn: aModel.
	modelContext := self modelContextFor: aModel.
	results := OPValidationResults new.
	(self validatesModelRoot and: [ validatedObjects noneSatisfy: [ :eachObject | eachObject == aModel ] ]) ifTrue: [
			self
				validateObject: aModel
				withRules: activeRules
				inModel: modelContext
				into: results ].
	validatedObjects do: [ :eachObject |
			self
				validateObject: eachObject
				withRules: activeRules
				inModel: modelContext
				into: results ].
	^ results
]

{ #category : 'accessing' }
OPModelValidator >> validateObject: anObject withRules: aRuleCollection inModel: aModelContext into: aValidationResults [

	aRuleCollection do: [ :eachRule | aValidationResults addResults: (eachRule validate: anObject inModel: aModelContext) ]
]

{ #category : 'accessing' }
OPModelValidator >> validatedObjectsIn: aModel [

	self subclassResponsibility
]

{ #category : 'accessing' }
OPModelValidator >> validatesModelRoot [

	^ true
]
