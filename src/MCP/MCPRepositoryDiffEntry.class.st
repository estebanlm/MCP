"
I represent one changed artifact (file, class or method) of an Iceberg diff, as exposed by the MCP repository tools.

I carry the repository-relative path, the change status (added, removed, modified or conflicted) and the contents on both sides of the change: oldContents is the version before the change and newContents the version after it. Removed artifacts have empty newContents and added artifacts have empty oldContents.
"
Class {
	#name : 'MCPRepositoryDiffEntry',
	#superclass : 'Object',
	#instVars : [
		'path',
		'status',
		'oldContents',
		'newContents'
	],
	#category : 'MCP-MCP-DTOs',
	#package : 'MCP',
	#tag : 'MCP-DTOs'
}

{ #category : 'instance creation' }
MCPRepositoryDiffEntry class >> path: aPathString status: aStatusString oldContents: anOldContentsString newContents: aNewContentsString [

	^ self new
		  initializePath: aPathString
		  status: aStatusString
		  oldContents: anOldContentsString
		  newContents: aNewContentsString
]

{ #category : 'accessing' }
MCPRepositoryDiffEntry >> asDictionary [

	^ {
		  (#path -> self path).
		  (#status -> self status).
		  (#oldContents -> self oldContents).
		  (#newContents -> self newContents) } asDictionary
]

{ #category : 'initialization' }
MCPRepositoryDiffEntry >> initializePath: aPathString status: aStatusString oldContents: anOldContentsString newContents: aNewContentsString [

	path := aPathString ifNil: [ '' ].
	status := aStatusString ifNil: [ '' ].
	oldContents := anOldContentsString ifNil: [ '' ].
	newContents := aNewContentsString ifNil: [ '' ].
	^ self
]

{ #category : 'accessing' }
MCPRepositoryDiffEntry >> newContents [

	^ newContents
]

{ #category : 'accessing' }
MCPRepositoryDiffEntry >> oldContents [

	^ oldContents
]

{ #category : 'accessing' }
MCPRepositoryDiffEntry >> path [

	^ path
]

{ #category : 'accessing' }
MCPRepositoryDiffEntry >> status [

	^ status
]
