"
I am the result of edit-repository operation=commitDiff.

I carry the repository metadata, the resolved commit metadata (id, short id, message, author and date) and one MCPRepositoryDiffEntry per artifact changed by the commit, together with a truncated flag telling whether the entry list was cut to keep the answer bounded.
"
Class {
	#name : 'MCPRepositoryCommitDiffResult',
	#superclass : 'Object',
	#instVars : [
		'repositoryInfo',
		'packageInfos',
		'commitId',
		'commitShortId',
		'commitMessage',
		'commitAuthor',
		'commitDate',
		'entries',
		'truncated'
	],
	#category : 'MCP-MCP-Results',
	#package : 'MCP',
	#tag : 'MCP-Results'
}

{ #category : 'instance creation' }
MCPRepositoryCommitDiffResult class >> repository: aRepository commit: aCommit entries: aCollectionOfEntries truncated: aBoolean [

	^ self new
		  initializeRepository: aRepository
		  commit: aCommit
		  entries: aCollectionOfEntries
		  truncated: aBoolean
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffResult >> asDictionary [

	^ {
		  (#repository -> self repositoryInfo asDictionary).
		  (#packages -> (self packageInfos collect: [ :each | each asDictionary ] as: Array)).
		  (#packageNames -> self repositoryInfo packageNames).
		  (#commitId -> self commitId).
		  (#commitShortId -> self commitShortId).
		  (#commitMessage -> self commitMessage).
		  (#commitAuthor -> self commitAuthor).
		  (#commitDate -> self commitDate).
		  (#entries -> (self entries collect: [ :each | each asDictionary ] as: Array)).
		  (#truncated -> self truncated).
		  (#repositoryLocation -> self repositoryInfo location) } asDictionary
]

{ #category : 'initialization' }
MCPRepositoryCommitDiffResult >> authorFromCommit: aCommit [

	^ [ aCommit normalizedAuthor ifNil: [ '' ] ]
		  on: Error
		  do: [ :e | '' ]
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffResult >> commitAuthor [

	^ commitAuthor ifNil: [ '' ]
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffResult >> commitDate [

	^ commitDate ifNil: [ '' ]
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffResult >> commitId [

	^ commitId ifNil: [ '' ]
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffResult >> commitMessage [

	^ commitMessage ifNil: [ '' ]
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffResult >> commitShortId [

	^ commitShortId ifNil: [ '' ]
]

{ #category : 'initialization' }
MCPRepositoryCommitDiffResult >> dateFromCommit: aCommit [

	^ [ aCommit datetime ifNil: [ '' ] ifNotNil: [ :date | date asString ] ]
		  on: Error
		  do: [ :e | '' ]
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffResult >> entries [

	^ entries ifNil: [ #(  ) ]
]

{ #category : 'initialization' }
MCPRepositoryCommitDiffResult >> idFromCommit: aCommit [

	(aCommit respondsTo: #id) ifTrue: [ ^ aCommit id asString ].
	^ aCommit asString
]

{ #category : 'initialization' }
MCPRepositoryCommitDiffResult >> initializeRepository: aRepository commit: aCommit entries: aCollectionOfEntries truncated: aBoolean [

	| packages |
	packages := aRepository workingCopy packages asArray asSortedCollection: [ :left :right |
		            left name asString <= right name asString ].
	packageInfos := packages collect: [ :each | MCPRepositoryPackageInfo fromPackage: each ].
	repositoryInfo := MCPRepositoryInfo fromRepository: aRepository.
	commitId := self idFromCommit: aCommit.
	commitShortId := self shortIdFromCommit: aCommit.
	commitMessage := self messageFromCommit: aCommit.
	commitAuthor := self authorFromCommit: aCommit.
	commitDate := self dateFromCommit: aCommit.
	entries := aCollectionOfEntries ifNil: [ #(  ) ].
	truncated := aBoolean ifNil: [ false ].
	^ self
]

{ #category : 'initialization' }
MCPRepositoryCommitDiffResult >> messageFromCommit: aCommit [

	(aCommit respondsTo: #comment) ifTrue: [ ^ aCommit comment ifNil: [ '' ] ].
	^ ''
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffResult >> packageInfos [

	^ packageInfos ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffResult >> repositoryInfo [

	^ repositoryInfo
]

{ #category : 'initialization' }
MCPRepositoryCommitDiffResult >> shortIdFromCommit: aCommit [

	| id |
	(aCommit respondsTo: #shortId) ifTrue: [ ^ aCommit shortId asString ].
	id := self idFromCommit: aCommit.
	^ id copyFrom: 1 to: (7 min: id size)
]

{ #category : 'accessing' }
MCPRepositoryCommitDiffResult >> truncated [

	^ truncated ifNil: [ false ]
]
