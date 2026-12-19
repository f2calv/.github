#!/usr/bin/env pwsh
#Requires -Version 7.6
#Requires -Modules @{ ModuleName = 'Pester'; RequiredVersion = '5.7.1' }

Describe 'Read-only issue audits' -Tag Unit {
    BeforeAll {
        . (Join-Path $PSScriptRoot 'IssueSetup.ps1')
        $scriptPath = Join-Path $PSScriptRoot '../Test-GitHubIssues.ps1'
        . (Join-Path $PSScriptRoot '../GitHubIssues.Common.ps1')
    }
    AfterAll { $env:PATH = $originalPath }
    It 'uses inherited dynamic fields, paginates and fails CI only on structural errors' {
        $PSNativeCommandUseErrorActionPreference = $false
        $output = & pwsh -NoProfile -File $scriptPath -Repository owner/example -Format Json -FailOnError
        $LASTEXITCODE | Should -Be 1
        $output | Should -Not -Match 'Synthetic example'
        $report = $output | ConvertFrom-Json
        $report.total | Should -Be 2
        $report.valid | Should -Be 1
        $report.repositories[0].source | Should -Be 'owner/.github'
        $report.repositories[0].issues[0].review | Should -Contain 'REVIEW:verification'
        $report.repositories[0].issues[1].errors | Should -Contain 'REQUIRED:problem'
        $report.repositories[0].issues[1].errors | Should -Contain 'CHECK:2'
        Test-Path $writes | Should -BeFalse
    }
    It 'does not fall through to inherited forms when a local directory contains only settings' {
        $cache = @{'owner/example'=@{
            issueTypes=@{nodes=@();pageInfo=@{hasNextPage=$false}}
            object=@{entries=@(@{name='config.yml'})}
        }}
        { Get-IssueContract 'owner/example' $cache } | Should -Throw '*suppress inheritance*'
    }
    It 'keeps a missing native type capability advisory and ignores headings inside code' {
        $contract = Get-IssueContract 'owner/.github' @{}
        $contract.types = @()
        $item = $sample.Clone()
        $item.issueType = $null
        $row = Test-IssueStructure $item $contract
        $row.errors | Should -BeNullOrEmpty
        $row.review | Should -Contain 'TYPE_UNAVAILABLE'
    }
    It 'recognizes reordered and duplicate sections, unchecked confirmations and empty answers' {
        $contract = Get-IssueContract 'owner/.github' @{}
        $bad = $sample.Clone()
        $bad.body = "### Confirm`n- [ ] Reviewed.`n### What matters`n_No response_`n### What matters"
        $row = Test-IssueStructure $bad $contract
        foreach ($code in 'DUPLICATE','ORDER','CHECK:2','REQUIRED:problem') { $row.errors | Should -Contain $code }
    }
    It 'preserves one selected issue as an editable array without inventing answers' {
        $output = & pwsh -NoProfile -File $scriptPath -Repository owner/example -IssueNumber 7 -Proposal
        $LASTEXITCODE | Should -Be 0
        $proposal = $output | ConvertFrom-Json
        $proposal.changes.Count | Should -Be 1
        $proposal.changes[0].body | Should -Be $valid
        $proposal.changes[0].headings[0] | Should -Be 'What matters'
    }
}
