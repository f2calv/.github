#!/usr/bin/env pwsh
#Requires -Version 7.6
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3.0
$request = [Console]::In.ReadToEnd() | ConvertFrom-Json -AsHashtable -DateKind String
$query = $request.query
$state = Join-Path $PSScriptRoot 'state.json'
$issue = Get-Content $state -Raw | ConvertFrom-Json -AsHashtable -DateKind String
if ($query.StartsWith('mutation')) {
    $edit = $request.variables.input
    Add-Content (Join-Path $PSScriptRoot 'writes.txt') ($edit.Keys -join ',')
    $issue.title = $edit.title
    $issue.body = $edit.body
    if ($edit['issueTypeId'] -eq 'task-id') { $issue.issueType = @{name='Task'} }
    $issue.updatedAt = 'changed'
    $issue | ConvertTo-Json -Depth 8 | Set-Content $state
    $data = @{updateIssue=@{issue=@{id=$edit.id}}}
} elseif ($query.Contains('issueTypes')) {
    $tree = $null
    if ($request.variables.name -eq '.github') {
        $tree = @{entries=@(@{name='example.yml';object=@{text=@'
title: "[Task]: "
type: Task
body:
  - type: textarea
    id: problem
    attributes: {label: What matters}
    validations: {required: true}
  - type: textarea
    id: verification
    attributes: {label: Demonstration}
  - type: checkboxes
    attributes:
      label: Confirm
      options:
        - {label: Reviewed., required: true}
'@}})}
    }
    $data = @{repository=@{visibility='PUBLIC';object=$tree;issueTypes=@{nodes=@(@{id='task-id';name='Task'});pageInfo=@{hasNextPage=$false}}}}
} elseif ($query.Contains('i7:issue(')) {
    $data = @{repository=@{i7=$issue}}
} elseif ($query.Contains('issues(first:')) {
    $first = !$request.variables.cursor
    if (!$first) { $issue.number = 8; $issue.body = '### Wrong' }
    $data = @{repository=@{issues=@{nodes=@($issue);pageInfo=@{hasNextPage=$first;endCursor='next'}}}}
} else { throw 'Unexpected fixture operation.' }
@{data=$data} | ConvertTo-Json -Depth 12 -Compress
