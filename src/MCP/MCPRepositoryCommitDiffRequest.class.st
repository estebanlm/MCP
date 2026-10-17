"
I am the parsed request for edit-repository operation=commitDiff.

I resolve the target repository reference and the commit identifier to diff. The commit is resolved against the repository by the matching command, which answers the per-artifact diff entries of the commit against its parent.
"
Class {
	#name : 'MCPRepositoryCommitDiffRequest',
	#superclass : 'Object',
	#instVars : [
		'repositoryReference',
		'commit'
	],
	#category : 'MCP-MCP-Requests',
	#package : 'MCP',
	#tag : 'MCP-Requests'
}

{ #category : 'instance creation' }
MCPRepositoryCommitDiffRequest class >> fromRequest: request tool: aTool [

	^ self new initializeFromRequest: request
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffRequest >> commit [

	^ commit
]

{ #category : 'initialization' }
MCPRepositoryCommitDiffRequest >> initializeFromRequest: request [

	repositoryReference := MCPRepositoryReferenceSpec fromRequest: request.
	commit := request stringArgumentNamed: 'commit'.
	^ self
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffRequest >> operation [

	^ 'commitDiff'
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffRequest >> repository [

	^ self repositoryReference repository
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffRequest >> repositoryReference [

	^ repositoryReference
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffRequest >> requestedContext [

	^ self repositoryReference requestedContext
]
