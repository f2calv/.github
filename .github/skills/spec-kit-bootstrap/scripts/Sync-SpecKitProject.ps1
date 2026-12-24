#!/usr/bin/env pwsh
#Requires -Version 7.6

<#
.SYNOPSIS
    Checks or updates the centrally owned Spec Kit governance in one or more projects.

.DESCRIPTION
    Replaces the shared section of each project's constitution, from the "## Shared Principles" heading
    to the "Everything below is specific to this repository." line, and the short specification
    template override. Text outside the shared section is preserved. Every project is validated before
    any file is written. Commits nothing.

.PARAMETER Path
    One or more Spec Kit project roots.

.PARAMETER Check
    Reports drift without writing, and exits with 1 when any file differs.

.EXAMPLE
    ./Sync-SpecKitProject.ps1 -Path ../example-app, ../example-api -Check

.EXAMPLE
    ./Sync-SpecKitProject.ps1 -Path ../example-app -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string[]]$Path,
    [switch]$Check
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3.0

$StartLine = '## Shared Principles'
$EndLine = 'Everything below is specific to this repository.'

#region Functions
function Read-NormalizedText {
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][string]$File)

    [IO.File]::ReadAllText($File).Replace("`r`n", "`n")
}

function Split-Constitution {
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory)][string]$Text,
        [Parameter(Mandatory)][string]$File
    )

    $Lines = $Text.Split("`n")
    $Starts = @(0..($Lines.Count - 1) | Where-Object { $Lines[$_] -ceq $StartLine })
    $Ends = @(0..($Lines.Count - 1) | Where-Object { $Lines[$_] -ceq $EndLine })
    if ($Starts.Count -ne 1 -or $Ends.Count -ne 1 -or $Starts[0] -ge $Ends[0]) {
        throw "'$File' needs exactly one '$StartLine' heading followed by one '$EndLine' line. Move its project principles below that line first."
    }

    @{
        Before = @($Lines | Select-Object -First $Starts[0]) -join "`n"
        Shared = $Lines[$Starts[0]..$Ends[0]] -join "`n"
        After  = @($Lines | Select-Object -Skip ($Ends[0] + 1)) -join "`n"
    }
}

function Sync-SpecKitProject {
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string[]]$Path,
        [Parameter(Mandatory)][string]$TemplateRoot,
        [switch]$Check
    )

    $TemplateFile = Join-Path $TemplateRoot 'constitution.md'
    $Shared = (Split-Constitution -Text (Read-NormalizedText $TemplateFile) -File $TemplateFile).Shared
    $SpecTemplate = Read-NormalizedText (Join-Path $TemplateRoot 'spec-template.md')

    $Plan = foreach ($Project in $Path) {
        $Constitution = Join-Path $Project '.specify' 'memory' 'constitution.md'
        if (-not (Test-Path -LiteralPath $Constitution -PathType Leaf)) {
            throw "'$Project' has no .specify/memory/constitution.md. Initialize Spec Kit first."
        }
        $Constitution = (Resolve-Path -LiteralPath $Constitution).ProviderPath
        $Current = Read-NormalizedText $Constitution
        $Parts = Split-Constitution -Text $Current -File $Constitution
        [pscustomobject]@{
            File    = $Constitution
            Current = $Current
            Desired = $Parts.Before, $Shared, $Parts.After -join "`n"
        }

        $ProjectRoot = (Resolve-Path -LiteralPath $Project).ProviderPath
        $Override = Join-Path $ProjectRoot '.specify' 'templates' 'overrides' 'spec-template.md'
        [pscustomobject]@{
            File    = $Override
            Current = (Test-Path -LiteralPath $Override -PathType Leaf) ? (Read-NormalizedText $Override) : $null
            Desired = $SpecTemplate
        }
    }

    foreach ($Item in $Plan) {
        $Status = 'Current'
        if ($Item.Current -cne $Item.Desired) {
            $Status = 'Drifted'
            if (-not $Check -and $PSCmdlet.ShouldProcess($Item.File, 'Update shared Spec Kit governance')) {
                [IO.Directory]::CreateDirectory((Split-Path $Item.File)) | Out-Null
                [IO.File]::WriteAllText($Item.File, $Item.Desired)
                $Status = 'Updated'
            }
        }
        [pscustomobject]@{ Status = $Status; File = $Item.File }
    }
}
#endregion

if ($MyInvocation.InvocationName -ne '.') {
    try {
        if (-not $Path) { throw 'Supply at least one Spec Kit project root with -Path.' }
        $TemplateRoot = Join-Path $PSScriptRoot '..' 'templates'
        $Results = @(Sync-SpecKitProject -Path $Path -TemplateRoot $TemplateRoot -Check:$Check)
        $Results
        $Drifted = @($Results | Where-Object Status -EQ 'Drifted')
        exit ($Check -and $Drifted.Count -gt 0 ? 1 : 0)
    }
    catch {
        Write-Error $_ -ErrorAction Continue
        exit 1
    }
}
