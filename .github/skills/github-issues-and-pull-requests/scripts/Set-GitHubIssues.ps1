#!/usr/bin/env pwsh
#Requires -Version 7.6
<#
.SYNOPSIS
    Preview or apply a reviewed issue migration batch.
.DESCRIPTION
    Validates the entire batch before writing. Rechecks each revision immediately before
    editing and verifies the published fields. Stops on the first failure without rollback.
.PARAMETER Repository
    One explicit owner/repository matching the proposal.
.PARAMETER Path
    Private JSON proposal from Test-GitHubIssues.ps1 -Proposal, edited by the reviewer.
.PARAMETER Apply
    Request writes after review. Without this switch, print a private JSON preview only.
.PARAMETER ApprovedDigest
    Exact preview digest approved by the maintainer. Required with Apply.
.EXAMPLE
    ./Set-GitHubIssues.ps1 -Repository owner/example -Path ./review.json
.NOTES
    Requires gh and yq v4. Apply requires issue write access. Never consume a plan from untrusted CI.
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
param(
    [string]$Repository,
    [string]$Path,
    [switch]$Apply,
    [string]$ApprovedDigest
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3.0
. (Join-Path $PSScriptRoot 'GitHubIssues.Common.ps1')

function Test-PublishedIssue {
    param([hashtable]$Issue, [hashtable]$Target)
    return $Issue.id -ceq $Target.id -and $Issue.title -ceq $Target.title -and
        $Issue.body.Replace("`r`n","`n") -ceq $Target.body -and $Issue.issueType?.name -ceq $Target.type
}

function Get-IssuePreview {
    param([string]$Repo, [hashtable]$Plan)
    if (!$Repo -or $Plan.repository -cne $Repo -or $Plan.version -ne 1 -or
        $Plan.changes -isnot [array] -or !$Plan.changes.Count -or $Plan.changes.Count -gt 50) {
        throw 'Expected a version 1 proposal for the explicit repository with 1-50 changes.'
    }
    $numbers = @($Plan.changes | ForEach-Object { $_.number })
    if (@($numbers | Sort-Object -Unique).Count -ne $numbers.Count -or
        @($numbers | Where-Object { $_ -isnot [long] -and $_ -isnot [int] }).Count) {
        throw 'Use unique integer issue numbers.'
    }
    $contract = Get-IssueContract $Repo @{}
    $current = @(Get-OpenIssue $Repo $numbers)
    $items = @(
        foreach ($change in $Plan.changes) {
            $issue = $current[[array]::IndexOf($numbers, $change.number)]
            $n = $issue.number
            if ($issue.id -cne $change.id -or $change.title -isnot [string] -or $change.body -isnot [string] -or
                !$change.title.Trim() -or !$change.body.Trim() -or $change.title -match '[\r\n]' -or !$contract.forms.Contains($change.form)) {
                throw "Invalid target for #$n. Review the issue, title, body and form."
            }
            $form = $contract.forms[$change.form]
            $type = $issue.issueType
            if ($form.type -and $contract.types.Count) {
                $type = $contract.types | Where-Object { $_.name -eq $form.type }
                if (!$type) { throw "Unavailable issue type for #$n." }
            }
            $candidate = [hashtable]::new($issue)
            $candidate.title = $change.title
            $candidate.body = $change.body.Replace("`r`n","`n")
            $candidate.issueType = $type
            $row = Test-IssueStructure $candidate $contract
            if ($row.errors.Count -or $row.form -cne $change.form) {
                throw "Review proposed form and structure for #${n}: $($row.errors -join ',')."
            }
            $target = [ordered]@{ id=$issue.id; title=$candidate.title; body=$candidate.body; type=${type}?.name }
            if (Test-PublishedIssue $issue $target) { continue }
            if ($issue.updatedAt -cne $change.updatedAt) { throw "Stale proposal for #$n. Regenerate and review." }
            $before = [ordered]@{ title=$issue.title; body=$issue.body; type=$issue.issueType?.name }
            [ordered]@{
                number=$n; updatedAt=$issue.updatedAt; before=$before; after=$target
                newTypeId=if ($before.type -cne $target.type) { $type.id } else { $null }
                review=$row.review
            }
        }
    )
    $preview = [ordered]@{ version=1; repository=$Repo; source=$contract.source; changes=$items }
    $bytes = [Text.Encoding]::UTF8.GetBytes(($preview | ConvertTo-Json -Compress -Depth 8))
    $preview.digest = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
    return $preview
}

function Invoke-IssueEdit {
    param([string]$Repo, [System.Collections.IDictionary]$Item)
    $n = $Item.number
    $live = Get-OpenIssue $Repo @($n)
    if ($live.id -cne $Item.after.id -or $live.updatedAt -cne $Item.updatedAt -or
        $live.body -cne $Item.before.body -or $live.title -cne $Item.before.title -or $live.issueType?.name -cne $Item.before.type) {
        throw "Issue #$n changed after preview. Stop and re-audit."
    }
    $inputData = @{ id=$live.id; title=$Item.after.title; body=$Item.after.body }
    if ($Item.newTypeId) { $inputData.issueTypeId = $Item.newTypeId }
    $mutation = 'mutation($input:UpdateIssueInput!){updateIssue(input:$input){issue{id}}}'
    $result = Invoke-IssueQuery $mutation @{input=$inputData}
    if ($result.updateIssue.issue.id -cne $live.id) { throw "Unexpected write result for #$n. Re-audit." }
    $published = Get-OpenIssue $Repo @($n)
    if (!(Test-PublishedIssue $published $Item.after)) { throw "Verification failed for #$n. Stop and re-audit." }
    "Verified #$n"
}

if ($MyInvocation.InvocationName -ne '.') {
    try {
        if (!$Path -or !$Repository) { throw 'Supply -Repository and -Path.' }
        $plan = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json -AsHashtable -DateKind String
        $preview = Get-IssuePreview $Repository $plan
        if (!$Apply) {
            $preview | ConvertTo-Json -Depth 8
        } elseif (!$preview.changes.Count) {
            'No changes.'
        } else {
            if ($ApprovedDigest -ne $preview.digest) { throw 'Missing or changed approval digest. Review a fresh preview.' }
            foreach ($item in $preview.changes) {
                if ($PSCmdlet.ShouldProcess("$Repository#$($item.number)", 'Publish reviewed issue changes')) {
                    Invoke-IssueEdit $Repository $item
                }
            }
        }
        exit 0
    } catch {
        Write-Error $_ -ErrorAction Continue
        exit 1
    }
}
