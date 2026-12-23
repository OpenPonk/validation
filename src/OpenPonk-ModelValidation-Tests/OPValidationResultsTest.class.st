"
Unit tests verifying validation result aggregation, nil safety, recursive flattening, deduplication, and severity queries.
"
Class {
	#name : 'OPValidationResultsTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ModelValidation-Tests-Results',
	#package : 'OpenPonk-ModelValidation-Tests',
	#tag : 'Results'
}

{ #category : 'tests' }
OPValidationResultsTest >> testAddResultIgnoresNilAndDeduplicates [

	| results element message duplicate |
	results := OPValidationResults new.
	element := OPTestValidationElement new name: 'Node'.
	message := OPValidationError for: element rule: nil text: 'Broken'.
	duplicate := OPValidationError for: element rule: nil text: 'Broken'.

	results
		addResult: nil;
		addResult: message;
		addResult: duplicate.

	self assert: results size equals: 1.
	self assert: results messages equals: { message }
]

{ #category : 'tests' }
OPValidationResultsTest >> testAddResultsFlattensNestedCollectionsAndResults [

	| results nestedResults element error warning info |
	results := OPValidationResults new.
	nestedResults := OPValidationResults new.
	element := OPTestValidationElement new name: 'Node'.
	error := OPValidationError for: element rule: nil text: 'E1'.
	warning := OPValidationWarning for: element rule: nil text: 'W1'.
	info := OPValidationInfo for: element rule: nil text: 'I1'.
	nestedResults addResult: info.

	results
		addResults: nil;
		addResults: error;
		addResults: {
				warning.
				nil.
				{ nestedResults } }.

	self assert: results messages equals: {
			error.
			warning.
			info }
]

{ #category : 'tests' }
OPValidationResultsTest >> testEmptyResults [

	| results element |
	results := OPValidationResults new.
	element := OPTestValidationElement new name: 'Node'.

	self assertEmpty: results messages.
	self assert: results size equals: 0.
	self assert: results isEmpty description: 'New results should be empty'.
	self deny: results isNotEmpty description: 'New results should not be non-empty'.
	self deny: results hasErrors description: 'Empty results should have no errors'.
	self deny: results hasWarnings description: 'Empty results should have no warnings'.
	self deny: results hasInfos description: 'Empty results should have no infos'.
	self assert: (results highestSeverityFor: element) isNil description: 'Unreported element should have nil severity'
]

{ #category : 'tests' }
OPValidationResultsTest >> testHighestSeverityPrefersWarningOverInfo [

	| results element |
	results := OPValidationResults new.
	element := OPTestValidationElement new name: 'Node'.
	results addResults: {
			(OPValidationInfo for: element rule: nil text: 'I').
			(OPValidationWarning for: element rule: nil text: 'W') }.

	self assert: (results highestSeverityFor: element) equals: #warning
]

{ #category : 'tests' }
OPValidationResultsTest >> testReferencedObjectsAndPrunedToLiveObjects [

	| results firstElement secondElement removedElement firstError secondError removedWarning nilInfo pruned |
	results := OPValidationResults new.
	firstElement := OPTestValidationElement new name: 'First'.
	secondElement := OPTestValidationElement new name: 'Second'.
	removedElement := OPTestValidationElement new name: 'Removed'.
	firstError := OPValidationError for: firstElement rule: nil text: 'E1'.
	secondError := OPValidationWarning for: firstElement rule: nil text: 'W1'.
	removedWarning := OPValidationWarning for: removedElement rule: nil text: 'Removed warning'.
	nilInfo := OPValidationInfo for: nil rule: nil text: 'General info'.
	results addResults: {
			firstError.
			secondError.
			removedWarning.
			nilInfo.
			(OPValidationInfo for: secondElement rule: nil text: 'I2') }.

	self assert: results referencedObjects equals: {
			firstElement.
			removedElement.
			secondElement }.

	pruned := results prunedToLiveObjects: (IdentitySet with: firstElement with: secondElement).
	self assert: pruned size equals: 4.
	self
		deny: (pruned messages anySatisfy: [ :eachMessage | eachMessage objectReference == removedElement ])
		description: 'Pruning must drop diagnostics targeting removed objects'.
	self
		assert: (pruned messages anySatisfy: [ :eachMessage | eachMessage objectReference isNil ])
		description: 'Pruning must preserve diagnostics without an object reference'.
	self assert: results size equals: 5
]

{ #category : 'tests' }
OPValidationResultsTest >> testSeverityQueriesAndFiltering [

	| results firstElement secondElement thirdElement error warning info |
	results := OPValidationResults new.
	firstElement := OPTestValidationElement new name: 'First'.
	secondElement := OPTestValidationElement new name: 'Second'.
	thirdElement := OPTestValidationElement new name: 'Third'.
	error := OPValidationError for: firstElement rule: nil text: 'E'.
	warning := OPValidationWarning for: firstElement rule: nil text: 'W'.
	info := OPValidationInfo for: secondElement rule: nil text: 'I'.
	results addResults: {
			warning.
			error.
			info }.

	self assert: results errors equals: { error }.
	self assert: results warnings equals: { warning }.
	self assert: results infos equals: { info }.
	self assert: results hasErrors description: 'Results containing error should report hasErrors'.
	self assert: results hasWarnings description: 'Results containing warning should report hasWarnings'.
	self assert: results hasInfos description: 'Results containing info should report hasInfos'.
	self assert: (results hasErrorsFor: firstElement) description: 'First element has an error'.
	self assert: (results hasWarningsFor: firstElement) description: 'First element has a warning'.
	self deny: (results hasInfosFor: firstElement) description: 'First element has no info'.
	self assert: (results hasInfosFor: secondElement) description: 'Second element has an info'.
	self assert: (results messagesFor: firstElement) equals: {
			warning.
			error }.
	self assert: (results messagesWithSeverity: 'Warning') equals: { warning }.
	self assert: (results highestSeverityFor: firstElement) equals: #error.
	self assert: (results highestSeverityFor: secondElement) equals: #info.
	self assert: (results highestSeverityFor: thirdElement) isNil description: 'Third element has no messages'
]
