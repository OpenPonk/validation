"
Ordered, deduplicated collection of validation diagnostics produced by one or more rules. Supports nil-safe and recursive aggregation of individual messages, collections, or nested result sets, and provides severity-based queries per model element.
"
Class {
	#name : 'OPValidationResults',
	#superclass : 'Object',
	#instVars : [
		'messages'
	],
	#category : 'OpenPonk-ModelValidation-Results',
	#package : 'OpenPonk-ModelValidation',
	#tag : 'Results'
}

{ #category : 'adding' }
OPValidationResults >> addResult: aValidationMessage [

	aValidationMessage ifNil: [ ^ self ].
	(messages includes: aValidationMessage) ifFalse: [ messages add: aValidationMessage ]
]

{ #category : 'adding' }
OPValidationResults >> addResults: anObject [

	anObject ifNil: [ ^ self ].
	(anObject isKindOf: self class) ifTrue: [
			anObject messages do: [ :eachMessage | self addResult: eachMessage ].
			^ self ].
	(anObject isCollection and: [ anObject isString not ]) ifTrue: [
			anObject do: [ :eachElement | self addResults: eachElement ].
			^ self ].
	self addResult: anObject
]

{ #category : 'accessing' }
OPValidationResults >> errors [

	^ (messages select: #isError) asArray
]

{ #category : 'accessing' }
OPValidationResults >> hasErrors [

	^ messages anySatisfy: #isError
]

{ #category : 'accessing' }
OPValidationResults >> hasErrorsFor: anObject [

	^ messages anySatisfy: [ :eachMessage | eachMessage isError and: [ eachMessage objectReference = anObject ] ]
]

{ #category : 'accessing' }
OPValidationResults >> hasInfos [

	^ messages anySatisfy: #isInfo
]

{ #category : 'accessing' }
OPValidationResults >> hasInfosFor: anObject [

	^ messages anySatisfy: [ :eachMessage | eachMessage isInfo and: [ eachMessage objectReference = anObject ] ]
]

{ #category : 'accessing' }
OPValidationResults >> hasWarnings [

	^ messages anySatisfy: #isWarning
]

{ #category : 'accessing' }
OPValidationResults >> hasWarningsFor: anObject [

	^ messages anySatisfy: [ :eachMessage | eachMessage isWarning and: [ eachMessage objectReference = anObject ] ]
]

{ #category : 'accessing' }
OPValidationResults >> highestSeverityFor: anObject [

	(self hasErrorsFor: anObject) ifTrue: [ ^ #error ].
	(self hasWarningsFor: anObject) ifTrue: [ ^ #warning ].
	(self hasInfosFor: anObject) ifTrue: [ ^ #info ].
	^ nil
]

{ #category : 'accessing' }
OPValidationResults >> infos [

	^ (messages select: #isInfo) asArray
]

{ #category : 'initialization' }
OPValidationResults >> initialize [

	super initialize.
	messages := OrderedCollection new
]

{ #category : 'accessing' }
OPValidationResults >> isEmpty [

	^ messages isEmpty
]

{ #category : 'accessing' }
OPValidationResults >> isNotEmpty [

	^ messages isNotEmpty
]

{ #category : 'accessing' }
OPValidationResults >> messages [

	^ messages asArray
]

{ #category : 'accessing' }
OPValidationResults >> messagesFor: anObject [

	^ (messages select: [ :eachMessage | eachMessage objectReference = anObject ]) asArray
]

{ #category : 'accessing' }
OPValidationResults >> messagesWithSeverity: aSeverityString [

	^ (messages select: [ :eachMessage | eachMessage severity = aSeverityString ]) asArray
]

{ #category : 'accessing' }
OPValidationResults >> prunedToLiveObjects: aLiveObjectCollection [

	| prunedResults |
	prunedResults := self class new.
	messages
		select: [ :eachMessage | eachMessage objectReference isNil or: [ aLiveObjectCollection includes: eachMessage objectReference ] ]
		thenDo: [ :eachMessage | prunedResults addResult: eachMessage ].
	^ prunedResults
]

{ #category : 'accessing' }
OPValidationResults >> referencedObjects [

	| seenObjects orderedObjects |
	seenObjects := IdentitySet new.
	orderedObjects := OrderedCollection new.
	messages do: [ :eachMessage |
			eachMessage objectReference ifNotNil: [ :targetObject |
					(seenObjects includes: targetObject) ifFalse: [
							seenObjects add: targetObject.
							orderedObjects add: targetObject ] ] ].
	^ orderedObjects asArray
]

{ #category : 'accessing' }
OPValidationResults >> size [

	^ messages size
]

{ #category : 'accessing' }
OPValidationResults >> warnings [

	^ (messages select: #isWarning) asArray
]
