#!/usr/bin/env pwsh
#Requires -Version 7.6

<#
.SYNOPSIS
    Runs disposable GitHub Actions runners in Docker, one container per job.

.DESCRIPTION
    Requests a just-in-time registration for each runner with the signed-in gh account, starts an
    unprivileged Linux container that serves one job, then removes the container and any registration
    left behind. Runners are served one after another. Stop with Ctrl+C.

.PARAMETER Repository
    Repository that owns the runner, as owner/name.

.PARAMETER Label
    Unique label that workflows select with runs-on.

.PARAMETER Image
    Runner image pinned to an exact version or sha256 digest.

.PARAMETER JobCount
    Number of jobs to serve before stopping.

.PARAMETER Cpus
    CPU limit for each container.

.PARAMETER MemoryGB
    Memory limit for each container, in gigabytes.

.PARAMETER AllowPublicRepository
    Accepts a public repository, provided GitHub requires approval for all external contributors.

.EXAMPLE
    ./Start-DockerRunner.ps1 -Repository example-owner/example-app -Label example-x64 -Image ghcr.io/actions/actions-runner:1.2.3 -WhatIf

.NOTES
    Needs gh with administration access to the repository, and Docker in Linux container mode.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$Repository,
    [string]$Label,
    [string]$Image,
    [ValidateRange(1, 100)][int]$JobCount = 1,
    [ValidateRange(1, 64)][int]$Cpus = 2,
    [ValidateRange(1, 256)][int]$MemoryGB = 4,
    [switch]$AllowPublicRepository
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
Set-StrictMode -Version 3.0

#region Functions
function Remove-RunnerRegistration {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][string]$Repository,
        [Parameter(Mandatory)][long]$Id
    )

    if (-not $PSCmdlet.ShouldProcess("$Repository runner $Id", 'Remove registration')) { return }
    $Output = gh api --method DELETE "repos/$Repository/actions/runners/$Id" 2>&1
    #GitHub already removed the registration when the runner completed its job.
    if ($LASTEXITCODE -ne 0 -and "$Output" -notmatch 'HTTP 404') {
        Write-Warning "Runner $Id may still be registered. Delete it in the repository's Actions runner settings."
    }
}

function Invoke-DisposableRunner {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Repository,
        [Parameter(Mandatory)][string]$Label,
        [Parameter(Mandatory)][string]$Image,
        [Parameter(Mandatory)][int]$Cpus,
        [Parameter(Mandatory)][int]$MemoryGB
    )

    $Name = '{0}-{1}' -f $Label, [guid]::NewGuid().ToString('N').Substring(0, 8)
    $Body = @{ name = $Name; runner_group_id = 1; labels = @($Label) } | ConvertTo-Json -Compress
    $Response = $Body | gh api --method POST "repos/$Repository/actions/runners/generate-jitconfig" --input -
    if ($LASTEXITCODE -ne 0) {
        throw "GitHub refused to register a runner for '$Repository'. Check that gh has administration access."
    }
    $Registration = "$Response" | ConvertFrom-Json

    try {
        #Docker copies the value from this process, so it never appears on a command line.
        $env:ACTIONS_RUNNER_INPUT_JITCONFIG = $Registration.encoded_jit_config
        Write-Host "Runner '$Name' is waiting for a job."
        docker run --rm --name $Name --label github-runner --env ACTIONS_RUNNER_INPUT_JITCONFIG `
            --cap-drop ALL --security-opt no-new-privileges --pids-limit 2048 `
            --cpus $Cpus --memory "${MemoryGB}g" $Image /home/runner/run.sh | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "Runner container '$Name' exited with code $LASTEXITCODE." }
    }
    finally {
        Remove-Item Env:ACTIONS_RUNNER_INPUT_JITCONFIG -ErrorAction SilentlyContinue
        #Let an interrupted runner cancel its job and deregister; killing it leaves both stuck on GitHub.
        docker stop --time 30 $Name 2>&1 | Out-Null
        docker rm --force $Name 2>&1 | Out-Null
        Remove-RunnerRegistration -Repository $Repository -Id $Registration.runner.id
    }
}

function Start-DockerRunner {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][string]$Repository,
        [Parameter(Mandatory)][string]$Label,
        [Parameter(Mandatory)][string]$Image,
        [int]$JobCount = 1,
        [int]$Cpus = 2,
        [int]$MemoryGB = 4,
        [switch]$AllowPublicRepository
    )

    if ($Repository -notmatch '^[\w.-]+/[\w.-]+$') { throw 'Supply -Repository as owner/name.' }
    if ($Label -notmatch '^[a-zA-Z0-9][a-zA-Z0-9-]{2,49}$' -or $Label -in 'self-hosted', 'linux', 'windows', 'macos', 'x64', 'arm64') {
        throw 'Supply a unique -Label of 3 to 50 letters, digits or hyphens, not a generic runner label.'
    }
    if ($Image -notmatch '(:\d+\.\d+\.\d+|@sha256:[0-9a-f]{64})$') {
        throw 'Pin -Image to an exact version such as 1.2.3, or to a sha256 digest.'
    }

    $Visibility = gh repo view $Repository --json visibility --jq .visibility
    if ($LASTEXITCODE -ne 0) { throw "Cannot read '$Repository' with gh." }
    if ($Visibility -eq 'PUBLIC') {
        if (-not $AllowPublicRepository) {
            throw "'$Repository' is public, so a fork can request this label. Add -AllowPublicRepository to accept that risk."
        }
        $Policy = gh api "repos/$Repository/actions/permissions/fork-pr-contributor-approval" --jq .approval_policy
        if ($LASTEXITCODE -ne 0 -or $Policy -ne 'all_external_contributors') {
            throw "Require approval for all external contributors in the Actions settings of '$Repository' first."
        }
    }
    $EngineOS = docker info --format '{{.OSType}}'
    if ($LASTEXITCODE -ne 0) { throw 'The container engine is not running.' }
    if ($EngineOS -ne 'linux') { throw 'Switch Docker to Linux containers.' }

    $Action = "Register and run $JobCount single-job runner(s) labelled '$Label' from $Image ($Cpus CPUs, $MemoryGB GB)"
    if (-not $PSCmdlet.ShouldProcess($Repository, $Action)) { return }
    foreach ($Job in 1..$JobCount) {
        Invoke-DisposableRunner -Repository $Repository -Label $Label -Image $Image -Cpus $Cpus -MemoryGB $MemoryGB
    }
}
#endregion

if ($MyInvocation.InvocationName -ne '.') {
    try {
        Start-DockerRunner @PSBoundParameters
        exit 0
    }
    catch {
        Write-Error $_ -ErrorAction Continue
        exit 1
    }
}
