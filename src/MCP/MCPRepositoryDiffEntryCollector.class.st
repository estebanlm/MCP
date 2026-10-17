"
I build the list of MCPRepositoryDiffEntry elements for an Iceberg diff.

I traverse the diff tree of an IceDiff (working copy or commit) and collect one entry per changed artifact, mapping each IceOperation to a status (added, removed, modified or conflicted) and its old (right) and new (left) contents. To keep MCP tool answers bounded, I cap the number of entries and truncate long contents, reporting that in my truncated flag.
"
Class {
	#name : 'MCPRepositoryDiffEntryCollector',
	#superclass : 'Object',
	#instVars : [
		'entries',
		'truncated'
	],
	#category : 'MCP-MCP-Utilities',
	#package : 'MCP',
	#tag : 'MCP-Utilities'
}

{ #category : 'instance creation' }
MCPRepositoryDiffEntryCollector class >> fromDiff: anIceDiff [
	"Answer a collector with one entry per changed artifact in anIceDiff."

	^ self new collectFromDiff: anIceDiff
]

{ #category : 'collecting' }
MCPRepositoryDiffEntryCollector >> collectFromDiff: anIceDiff [

	entries := OrderedCollection new.
	truncated := false.
	[ anIceDiff ifNotNil: [ :diff | diff tree ifNotNil: [ :rootNode | self collectFromNode: rootNode ] ] ]
		on: Error
		do: [ :e | truncated := true ].
	^ self
]

{ #category : 'collecting' }
MCPRepositoryDiffEntryCollector >> collectFromNode: aNode [

	| operation entry |
	self hasReachedMaxEntries ifTrue: [
			truncated := true.
			^ self ].
	operation := aNode value.
	(operation isKindOf: IceOperation) ifTrue: [
			operation hasChanges ifTrue: [
					entry := self entryFromNode: aNode.
					entry ifNotNil: [ entries add: entry ] ] ].
	aNode children do: [ :eachChild | self collectFromNode: eachChild ]
]

{ #category : 'collecting' }
MCPRepositoryDiffEntryCollector >> contentsFrom: aContentsString definition: anIceDefinition [

	(aContentsString isNil or: [ aContentsString isEmpty ]) ifTrue: [ ^ '' ].
	((anIceDefinition respondsTo: #isBinary) and: [ anIceDefinition isBinary ]) ifTrue: [ ^ '(binary file, contents omitted)' ].
	^ self truncatedContentsFrom: aContentsString
]

{ #category : 'accessing' }
MCPRepositoryDiffEntryCollector >> entries [

	^ entries ifNil: [ #(  ) ]
]

{ #category : 'collecting' }
MCPRepositoryDiffEntryCollector >> entryFromNode: aNode [

	| operation status |
	operation := aNode value.
	status := self statusForOperation: operation.
	status ifNil: [ ^ nil ].
	^ MCPRepositoryDiffEntry
		  path: aNode path pathString
		  status: status
		  oldContents: (self contentsFrom: operation rightContents definition: operation definition)
		  newContents: (self contentsFrom: operation leftContents definition: operation definition)
]

{ #category : 'testing' }
MCPRepositoryDiffEntryCollector >> hasReachedMaxEntries [

	^ entries size >= self maxEntries
]

{ #category : 'accessing' }
MCPRepositoryDiffEntryCollector >> maxContentSize [

	^ 4000
]

{ #category : 'accessing' }
MCPRepositoryDiffEntryCollector >> maxEntries [

	^ 50
]

{ #category : 'collecting' }
MCPRepositoryDiffEntryCollector >> statusForOperation: anIceOperation [

	anIceOperation isConflict ifTrue: [ ^ 'conflicted' ].
	anIceOperation isAddition ifTrue: [ ^ 'added' ].
	anIceOperation isRemoval ifTrue: [ ^ 'removed' ].
	anIceOperation isModification ifTrue: [ ^ 'modified' ].
	^ nil
]

{ #category : 'accessing' }
MCPRepositoryDiffEntryCollector >> truncated [

	^ truncated ifNil: [ false ]
]

{ #category : 'collecting' }
MCPRepositoryDiffEntryCollector >> truncatedContentsFrom: aContentsString [

	aContentsString size <= self maxContentSize ifTrue: [ ^ aContentsString ].
	truncated := true.
	^ (aContentsString copyFrom: 1 to: self maxContentSize) , '... (truncated)'
]
