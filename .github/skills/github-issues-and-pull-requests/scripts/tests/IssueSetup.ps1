#!/usr/bin/env pwsh
#Requires -Version 7.6
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3.0
$originalPath = $env:PATH
Copy-Item (Join-Path $PSScriptRoot 'IssueFixture.ps1') $TestDrive
if ($IsWindows) {
    Set-Content (Join-Path $TestDrive 'gh.cmd') '@pwsh -NoProfile -File "%~dp0IssueFixture.ps1"'
} else {
    $fake = Join-Path $TestDrive 'gh'
    Set-Content $fake @('#!/bin/sh', 'exec pwsh -NoProfile -File "$(dirname "$0")/IssueFixture.ps1"')
    & chmod +x $fake
}
$env:PATH = $TestDrive + [IO.Path]::PathSeparator + $originalPath
$resolved = Get-Command gh -CommandType Application -TotalCount 1
if ((Split-Path $resolved.Source) -ne $TestDrive) { throw 'Missing isolated gh fixture.' }
$state = Join-Path $TestDrive 'state.json'
$writes = Join-Path $TestDrive 'writes.txt'
$valid = @'
### What matters

Synthetic example
```
### Not a field
```
### Confirm
- [x] Reviewed.
'@
$sample = @{
    id='sample'; number=7; title='[Task]: Example'; state='OPEN'; updatedAt='original'; body=$valid
    issueType=@{name='Task'}; labels=@{nodes=@();pageInfo=@{hasNextPage=$false}}
    parent=$null; milestone=$null; subIssues=@{totalCount=0}
}
$sample | ConvertTo-Json -Depth 6 | Set-Content $state
