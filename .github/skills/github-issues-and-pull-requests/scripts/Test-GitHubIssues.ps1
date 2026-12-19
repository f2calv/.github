#!/usr/bin/env pwsh
#Requires -Version 7.6
<#
.SYNOPSIS
    Audit open GitHub issues against their effective YAML forms.
.DESCRIPTION
    Read-only. Reports structural errors separately from advisory triage findings.
.PARAMETER Repository
    Explicit owner/repository names. Defaults to the repository selected by gh.
.PARAMETER IssueNumber
    Limit one repository to up to 50 open issues.
.PARAMETER Format
    Text or compact JSON.
.PARAMETER FindingsOnly
    Omit issue rows without errors or review signals.
.PARAMETER SummaryOnly
    Omit all issue rows.
.PARAMETER Proposal
    Export a private editable JSON draft for one repository. Contains issue content.
.PARAMETER FailOnError
    Return exit code 1 for structural errors as well as operational failures.
.EXAMPLE
    ./Test-GitHubIssues.ps1 -Repository owner/example -Format Json -FindingsOnly
.NOTES
    Requires authenticated gh with repository contents and issue read access and Mike Farah yq v4.
#>
[CmdletBinding()]
param(
    [string[]]$Repository,
    [int[]]$IssueNumber,
    [ValidateSet('Text','Json')][string]$Format = 'Text',
    [switch]$FindingsOnly,
    [switch]$SummaryOnly,
    [switch]$Proposal,
    [switch]$FailOnError
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3.0
. (Join-Path $PSScriptRoot 'GitHubIssues.Common.ps1')

function Get-IssueAudit {
    param([string[]]$Repositories, [int[]]$Numbers, [switch]$OnlyFindings, [switch]$OnlySummary)
    $cache = @{}
    $reports = @(
        foreach ($repo in ($Repositories | Sort-Object -Unique)) {
            $contract = Get-IssueContract $repo $cache
            $rows = @(Get-OpenIssue $repo $Numbers | ForEach-Object { Test-IssueStructure $_ $contract })
            $invalid = @($rows | Where-Object { $_.errors.Count }).Count
            $total = $rows.Count
            $selected = @($rows | Where-Object { !$OnlySummary -and (!$OnlyFindings -or $_.errors.Count -or $_.review.Count) })
            [ordered]@{
                repository=$repo; source=$contract.source; total=$total; valid=$total-$invalid; invalid=$invalid
                legacy=@($rows | Where-Object { 'LEGACY' -in $_.errors }).Count
                review=@($rows | Where-Object { $_.review.Count }).Count
                coverage=if ($total) { [math]::Round(100*($total-$invalid)/$total, 1) } else { $null }
                issues=$selected
            }
        }
    )
    $total = 0
    $invalid = 0
    foreach ($report in $reports) { $total += $report.total; $invalid += $report.invalid }
    return [ordered]@{
        version=1; total=$total; valid=$total-$invalid; invalid=$invalid
        coverage=if ($total) { [math]::Round(100*($total-$invalid)/$total, 1) } else { $null }
        repositories=$reports
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    try {
        if (!$Repository) {
            $gh = Get-Command gh -CommandType Application -TotalCount 1
            $Repository = @(& $gh.Source repo view --json nameWithOwner --jq .nameWithOwner)
            if ($LASTEXITCODE -ne 0 -or $Repository.Count -ne 1) { throw 'Specify -Repository owner/repository.' }
        }
        if ($IssueNumber -and $Repository.Count -ne 1) { throw 'Use -IssueNumber with a single repository.' }
        if ($PSBoundParameters.ContainsKey('IssueNumber') -and (!$IssueNumber.Count -or @($IssueNumber | Where-Object { $_ -lt 1 }).Count)) {
            throw 'Use positive issue numbers.'
        }
        if ($Proposal) {
            if ($Repository.Count -ne 1 -or $SummaryOnly -or $FindingsOnly -or $FailOnError) { throw 'Select one repository without report filters or CI gates for a proposal.' }
            $contract = Get-IssueContract $Repository[0] @{}
            $changes = @(
                foreach ($issue in (Get-OpenIssue $Repository[0] @($IssueNumber | Sort-Object -Unique))) {
                    $row = Test-IssueStructure $issue $contract
                    if (!$row.errors.Count -and !$IssueNumber) { continue }
                    $form = $contract.forms[$row.form ?? '']
                    [ordered]@{
                        number=$issue.number; id=$issue.id; updatedAt=$issue.updatedAt; form=$row.form
                        title=if ($form -and $form.prefix) { $form.prefix + ($issue.title -replace '^\[[^]]+\]:\s*','') } else { $issue.title }
                        body=$issue.body; headings=@(if ($form) { $form.labels })
                    }
                }
            )
            if ($changes.Count -gt 50) { throw 'Select up to 50 issues with -IssueNumber for each review batch.' }
            [ordered]@{ version=1; repository=$Repository[0]; changes=$changes } | ConvertTo-Json -Depth 6
            exit 0
        }
        $result = Get-IssueAudit $Repository @($IssueNumber | Sort-Object -Unique) -OnlyFindings:$FindingsOnly -OnlySummary:$SummaryOnly
        if ($Format -eq 'Json') { $result | ConvertTo-Json -Depth 8 -Compress }
        else {
            foreach ($report in $result.repositories) {
                "$($report.repository) [$($report.source)]: $($report.valid)/$($report.total) valid; $($report.legacy) legacy; $($report.review) advisory"
                foreach ($row in $report.issues) {
                    "#$($row.number) $($row.form) $(if ($row.errors.Count) { $row.errors -join ',' } else { 'PASS' }) $($row.review -join ',')".TrimEnd()
                }
            }
        }
        if ($FailOnError -and $result.invalid) { exit 1 }
        exit 0
    } catch {
        Write-Error $_ -ErrorAction Continue
        exit 1
    }
}
