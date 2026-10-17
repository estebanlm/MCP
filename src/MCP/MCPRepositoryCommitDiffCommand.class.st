"
I am the command for edit-repository operation=commitDiff.

I resolve the requested commit against the repository, diff it against its parent and answer an MCPRepositoryCommitDiffResult with one entry per changed artifact. The commit identifier is resolved with git revparse semantics, so full or short ids, branch names and tags are accepted.
"
Class {
	#name : 'MCPRepositoryCommitDiffCommand',
	#superclass : 'Object',
	#instVars : [
		'tool',
		'request'
	],
	#category : 'MCP-MCP-Commands',
	#package : 'MCP',
	#tag : 'MCP-Commands'
}

{ #category : 'instance creation' }
MCPRepositoryCommitDiffCommand class >> tool: aTool request: aRequest [

	^ self new initializeTool: aTool request: aRequest
]

{ #category : 'execution' }
MCPRepositoryCommitDiffCommand >> commitFromRepository: aRepository [

	| commit |
	commit := aRepository commitAt: self request commit.
	(commit isNil or: [ commit isUnknownCommit ]) ifTrue: [ self signalUnknownCommit: self request commit ].
	^ commit
]

{ #category : 'execution' }
MCPRepositoryCommitDiffCommand >> diffForCommit: aCommit [

	aCommit parent ifNil: [
			MCPCommandError
				signalErrorCode: #CommitHasNoParent
				message: 'Commit ' , aCommit shortId asString , ' has no parent commit to diff against.'
				details: self request requestedContext ].
	^ IceDiff from: aCommit to: aCommit parent
]

{ #category : 'execution' }
MCPRepositoryCommitDiffCommand >> execute [

	| collector commit diff repository result |
	^ self tool
		  executeEditOperation: 'commitDiff'
		  force: false
		  requestedContext: self request requestedContext
		  work: [
				  repository := self request repository.
				  commit := self commitFromRepository: repository.
				  diff := self diffForCommit: commit.
				  collector := MCPRepositoryDiffEntryCollector fromDiff: diff.
				  result := MCPRepositoryCommitDiffResult
					            repository: repository
					            commit: commit
					            entries: collector entries
					            truncated: collector truncated ]
		  successResult: [ :warningMessages |
				  self tool
					  successResultText: 'Computed diff of commit ' , result commitShortId , ' for ' , result repositoryInfo name , '.'
					  data: (self tool dataForRepositoryCommitDiffResult: result)
					  warnings: warningMessages ]
		  failureSummary: [ :error | 'Failed to compute commit diff: ' , (error messageText ifNil: [ error asString ]) ]
]

{ #category : 'initialization' }
MCPRepositoryCommitDiffCommand >> initializeTool: aTool request: aRequest [

	tool := aTool.
	request := aRequest.
	^ self
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffCommand >> request [

	^ request
]

{ #category : 'execution' }
MCPRepositoryCommitDiffCommand >> signalUnknownCommit: aCommitId [

	MCPCommandError
		signalErrorCode: #CommitNotFound
		message: 'No commit in the repository matches ' , aCommitId
		details: (self request requestedContext copy
				 at: #commit put: aCommitId;
				 yourself)
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffCommand >> tool [

	^ tool
]
