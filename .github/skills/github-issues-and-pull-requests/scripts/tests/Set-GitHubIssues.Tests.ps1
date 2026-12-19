#!/usr/bin/env pwsh
#Requires -Version 7.6
#Requires -Modules @{ ModuleName = 'Pester'; RequiredVersion = '5.7.1' }

Describe 'Reviewed issue migrations' -Tag Unit {
    BeforeAll {
        . (Join-Path $PSScriptRoot 'IssueSetup.ps1')
        $scriptPath = Join-Path $PSScriptRoot '../Set-GitHubIssues.ps1'
        $planPath = Join-Path $TestDrive 'proposal.json'
        $parameters = @('-NoProfile','-File',$scriptPath,'-Repository','owner/example','-Path',$planPath)
    }
    BeforeEach {
        $old = $sample.Clone()
        $old.issueType = @{name='Feature'}
        $old | ConvertTo-Json -Depth 6 | Set-Content $state
        if (Test-Path $writes) { Remove-Item -LiteralPath $writes }
        $edit = @{number=7; id='sample'; updatedAt='original'; title='[Task]: Revised'; form='Task'; body=$valid}
        $plan = @{version=1; repository='owner/example'; changes=@($edit)}
        $plan | ConvertTo-Json -Depth 6 | Set-Content $planPath
    }
    AfterAll { $env:PATH = $originalPath }
    It 'refuses a different target repository or duplicate issue before any edit' {
        $PSNativeCommandUseErrorActionPreference = $false
        foreach ($case in 'repository','duplicate') {
            $plan.repository = if ($case -eq 'repository') { 'owner/other' } else { 'owner/example' }
            if ($case -eq 'duplicate') { $plan.changes += $edit }
            $plan | ConvertTo-Json -Depth 6 | Set-Content $planPath
            $message = & pwsh @parameters -Apply -ApprovedDigest wrong '-Confirm:$false' 2>&1
            $LASTEXITCODE | Should -Be 1
            ($message -join "`n") | Should -Match 'explicit repository|unique integer'
        }
        Test-Path $writes | Should -BeFalse
    }
    It 'previews, respects WhatIf, verifies one scoped write and skips a completed edit' {
        $preview = (& pwsh @parameters) | ConvertFrom-Json
        $LASTEXITCODE | Should -Be 0
        $preview.changes[0].before.type | Should -Be 'Feature'
        $preview.changes[0].after.type | Should -Be 'Task'
        $apply = $parameters + @('-Apply','-ApprovedDigest',$preview.digest,'-Confirm:$false')
        & pwsh @apply -WhatIf | Out-Null
        $LASTEXITCODE | Should -Be 0
        Test-Path $writes | Should -BeFalse
        & pwsh @apply | Should -Match 'Verified #7'
        $LASTEXITCODE | Should -Be 0
        & pwsh @apply | Should -Match 'No changes'
        $LASTEXITCODE | Should -Be 0
        $keys = @(Get-Content $writes)
        $keys.Count | Should -Be 1
        ($keys[0].Split(',') | Sort-Object) -join ',' | Should -Be 'body,id,issueTypeId,title'
    }
    It 'rejects stale input, invalid content and incorrect approval without writing' {
        $PSNativeCommandUseErrorActionPreference = $false
        foreach ($case in 'approval','body','stale') {
            if ($case -eq 'body') { $edit.body='invalid' }
            if ($case -eq 'stale') { $edit.body=$valid; $edit.updatedAt='older' }
            $plan | ConvertTo-Json -Depth 6 | Set-Content $planPath
            $message = & pwsh @parameters -Apply -ApprovedDigest wrong '-Confirm:$false' 2>&1
            $LASTEXITCODE | Should -Be 1
            ($message -join "`n") | Should -Match $(@{approval='digest';body='structure';stale='Stale'}[$case])
        }
        Test-Path $writes | Should -BeFalse
    }
}
