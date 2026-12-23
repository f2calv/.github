#Requires -Modules @{ ModuleName = 'Pester'; RequiredVersion = '5.7.1' }

BeforeAll {
    $script:ScriptPath = Join-Path $PSScriptRoot '..\Find-Pii.ps1'
    . $script:ScriptPath

    function Initialize-TestRepository {
        param(
            [Parameter(Mandatory = $true)]
            [string]$Path,

            [Parameter(Mandatory = $false)]
            [switch]$IncludeSeedFile
        )

        New-Item -ItemType Directory -Path $Path -Force | Out-Null
        & git -C $Path init --quiet
        if ($LASTEXITCODE -ne 0) {
            throw 'Failed to initialize the synthetic Git repository.'
        }

        'appsettings.Local.json' | Set-Content -LiteralPath (Join-Path $Path '.gitignore')
        if ($IncludeSeedFile) {
            @{
                Endpoint           = 'https://api.private.invalid'
                Phone              = '+15555550123'
                Address            = '10.20.30.40'
                Storage            = 'https://syntheticacct.blob.core.windows.net/container'
                AzureEntraTenantId = '11111111-2222-3333-4444-555555555555'
            } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $Path 'appsettings.Local.json')
        }
    }

    function Add-TestTrackedFile {
        param(
            [Parameter(Mandatory = $true)]
            [string]$RepositoryPath,

            [Parameter(Mandatory = $true)]
            [string]$Content
        )

        $FilePath = Join-Path $RepositoryPath 'tracked.txt'
        $Content | Set-Content -LiteralPath $FilePath
        & git -C $RepositoryPath add .gitignore tracked.txt
        if ($LASTEXITCODE -ne 0) {
            throw 'Failed to stage the synthetic test files.'
        }
    }

    Mock Write-Host {}
}

Describe 'Invoke-PiiScan' -Tag 'Unit' {
    It 'Works without private workstation guidance or feed configuration' {
        $RepositoryPath = Join-Path $TestDrive 'ordinary-workstation'
        Initialize-TestRepository -Path $RepositoryPath
        Add-TestTrackedFile -RepositoryPath $RepositoryPath `
            -Content 'https://api.nuget.org/v3/index.json https://registry.npmjs.org/'

        $Result = Invoke-PiiScan -RepoRoot $RepositoryPath -SeedFile @('missing-local.json')

        $Result.Seeds.Count | Should -Be 0
        $Result.Findings.Count | Should -Be 0
        $Result.HighConfidenceHits | Should -Be 0
    }

    It 'Blocks an explicit confidential feed path without blocking its shared public host' {
        $RepositoryPath = Join-Path $TestDrive 'confidential-feed'
        Initialize-TestRepository -Path $RepositoryPath
        $PrivateEndpoint = 'https://packages.example.com/private-team/v3/index.json'
        Add-TestTrackedFile -RepositoryPath $RepositoryPath `
            -Content "$PrivateEndpoint https://packages.example.com/public/v3/index.json"

        $Result = Invoke-PiiScan -RepoRoot $RepositoryPath -SeedFile @() -PrivateTerm @($PrivateEndpoint)

        $Result.HighConfidenceHits | Should -Be 1
        $Result.Findings[0].Value | Should -Be $PrivateEndpoint
        $Result.Findings[0].Pattern | Should -Not -Match 'private-team'
    }

    It 'Scans explicitly selected generated text and keeps console output redacted' {
        $RepositoryPath = Join-Path $TestDrive 'generated-feed-leak'
        Initialize-TestRepository -Path $RepositoryPath
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content 'Public source only.'
        $PrivateEndpoint = 'https://packages.example.com/private-team/v3/index.json'
        $ArtifactPath = Join-Path $RepositoryPath 'search-index.json'
        @{ text = $PrivateEndpoint } | ConvertTo-Json | Set-Content -LiteralPath $ArtifactPath

        $Result = Invoke-PiiScan -RepoRoot $RepositoryPath -SeedFile @() `
            -PrivateTerm @($PrivateEndpoint) -ScanFile @($ArtifactPath)

        $Result.HighConfidenceHits | Should -Be 1
        $Result.Findings[0].Source | Should -Be 'additional-file'
        Should -Invoke Write-Host -Times 0 -Exactly -ParameterFilter {
            "$Object" -match 'private-team'
        }
    }

    It 'Allows the shared Microsoft authority domain while retaining private-domain and tenant seeds' {
        $RepositoryPath = Join-Path $TestDrive 'public-identity-authority'
        Initialize-TestRepository -Path $RepositoryPath
        @{
            Authority       = 'https://login.microsoftonline.com/11111111-2222-3333-4444-555555555555'
            PrivateEndpoint = 'https://api.private.invalid'
            TenantId        = '11111111-2222-3333-4444-555555555555'
        } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $RepositoryPath 'appsettings.Local.json')
        Add-TestTrackedFile -RepositoryPath $RepositoryPath `
            -Content 'https://login.microsoftonline.com/11111111-2222-3333-4444-555555555555 private.invalid'

        $Result = Invoke-PiiScan -RepoRoot $RepositoryPath -SeedFile @('appsettings.Local.json')

        $Result.Seeds | Should -Not -Contain 'microsoftonline.com'
        $Result.Seeds | Should -Contain 'private.invalid'
        $Result.Seeds | Should -Contain '11111111-2222-3333-4444-555555555555'
        $Result.HighConfidenceHits | Should -Be 2
    }

    It 'Extracts exact synthetic seeds from a local configuration file' {
        $RepositoryPath = Join-Path $TestDrive 'seed-extraction'
        Initialize-TestRepository -Path $RepositoryPath -IncludeSeedFile
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content 'No private values here.'

        $Result = Invoke-PiiScan `
            -RepoRoot $RepositoryPath `
            -SeedFile @('appsettings.Local.json')

        $Result.Seeds | Should -Contain 'private.invalid'
        $Result.Seeds | Should -Contain '+15555550123'
        $Result.Seeds | Should -Contain '10.20.30.40'
        $Result.Seeds | Should -Contain 'syntheticacct'
        $Result.Seeds | Should -Contain '11111111-2222-3333-4444-555555555555'
    }

    It 'Classifies working-tree seed and heuristic findings while dropping allowlisted values' {
        $RepositoryPath = Join-Path $TestDrive 'working-tree'
        Initialize-TestRepository -Path $RepositoryPath -IncludeSeedFile
        Add-TestTrackedFile `
            -RepositoryPath $RepositoryPath `
            -Content 'private.invalid user@sample.invalid user@example.com 192.168.1.100'

        $Result = Invoke-PiiScan `
            -RepoRoot $RepositoryPath `
            -SeedFile @('appsettings.Local.json')

        @($Result.Findings.Source | Select-Object -Unique) | Should -Be @('working-tree')
        @($Result.Findings | Where-Object Value -eq 'private.invalid').Confidence | Should -Contain 'seed'
        @($Result.Findings | Where-Object Value -eq 'user@sample.invalid').Confidence | Should -Contain 'heuristic'
        @($Result.Findings | Where-Object Value -eq 'user@example.com').Confidence | Should -Contain 'heuristic'
        @($Result.Findings.Value) | Should -Not -Contain '192.168.1.100'
    }

    It 'Returns no high-confidence hits for heuristic-only findings' {
        $RepositoryPath = Join-Path $TestDrive 'heuristic-only'
        Initialize-TestRepository -Path $RepositoryPath
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content 'user@sample.invalid'

        $Result = Invoke-PiiScan -RepoRoot $RepositoryPath -SeedFile @()

        $Result.SeedHits | Should -Be 0
        $Result.HighConfidenceHits | Should -Be 0
        @($Result.Findings).Count | Should -Be 1
    }

    It 'Classifies Windows and Unix user-profile paths as high confidence' {
        $RepositoryPath = Join-Path $TestDrive 'user-profile-paths'
        Initialize-TestRepository -Path $RepositoryPath
        $WindowsPath = 'C:' + '\Users\' + 'sample-user\source\repository'
        $MacPath = '/' + 'Users/sample-user/source/repository'
        $LinuxPath = '/' + 'home/sample-user/source/repository'
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content "$WindowsPath $MacPath $LinuxPath"

        $Result = Invoke-PiiScan -RepoRoot $RepositoryPath -SeedFile @()

        $Result.HighConfidenceHits | Should -Be 3
        @($Result.Findings.Confidence | Select-Object -Unique) | Should -Be @('user-path')
    }

    It 'Allows generic container profiles and hidden home directories' {
        $RepositoryPath = Join-Path $TestDrive 'generic-profile-paths'
        Initialize-TestRepository -Path $RepositoryPath
        $ContainerPath = '/' + 'home/vscode/workspace'
        $ApplicationPath = '/' + 'home/app/data'
        $RunnerPath = '/' + 'home/runner/work/repository'
        $HiddenPath = '/' + 'home/.local/share'
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content "$ContainerPath $ApplicationPath $RunnerPath $HiddenPath"

        $Result = Invoke-PiiScan -RepoRoot $RepositoryPath -SeedFile @()

        $Result.HighConfidenceHits | Should -Be 0
        @($Result.Findings).Count | Should -Be 0
    }

    It 'Allows standard container accounts only in mountPath values' {
        $RepositoryPath = Join-Path $TestDrive 'container-mount-paths'
        Initialize-TestRepository -Path $RepositoryPath
        $UbuntuHome = '/' + 'home/ubuntu'
        $ArgoHome = '/' + 'home/argocd'
        $SampleHome = '/' + 'home/sample-user'
        $Content = @(
            "mountPath: $UbuntuHome/data"
            "# - mountPath: $ArgoHome/plugins"
            "hostPath: $UbuntuHome/data"
            "mountPath: $SampleHome/data"
        ) -join "`n"
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content $Content

        $Result = Invoke-PiiScan -RepoRoot $RepositoryPath -SeedFile @()

        $Result.HighConfidenceHits | Should -Be 2
        @($Result.Findings | ForEach-Object Value) | Should -Contain $UbuntuHome
        @($Result.Findings | ForEach-Object Value) | Should -Contain $SampleHome
    }

    It 'Blocks an explicitly private container mount path' {
        $RepositoryPath = Join-Path $TestDrive 'private-container-mount'
        Initialize-TestRepository -Path $RepositoryPath
        $UbuntuHome = '/' + 'home/ubuntu'
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content "mountPath: $UbuntuHome/data"

        $Result = Invoke-PiiScan -RepoRoot $RepositoryPath -SeedFile @() -PrivateTerm @($UbuntuHome)

        $Result.HighConfidenceHits | Should -BeGreaterThan 0
        @($Result.Findings | Where-Object Confidence -eq 'seed' | ForEach-Object Value) |
            Should -Contain $UbuntuHome
    }

    It 'Throws when git grep fails' {
        $RepositoryPath = Join-Path $TestDrive 'git-failure'
        Initialize-TestRepository -Path $RepositoryPath
        Mock git {
            $global:LASTEXITCODE = 128
            'fatal: synthetic repository failure'
        }

        {
            Invoke-PiiScan -RepoRoot $RepositoryPath -SeedFile @()
        } | Should -Throw '*git grep failed with exit code 128*synthetic repository failure*'
    }
}


Describe 'Find-Pii script exit behavior' -Tag 'Unit' {
    It 'Fails the process for a generated confidential endpoint without printing the endpoint' {
        $RepositoryPath = Join-Path $TestDrive 'artifact-process-gate'
        Initialize-TestRepository -Path $RepositoryPath
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content 'Public content.'
        $PrivateEndpoint = 'https://packages.example.com/private-team/v3/index.json'
        $ArtifactPath = Join-Path $RepositoryPath 'generated.html'
        $PrivateEndpoint | Set-Content -LiteralPath $ArtifactPath

        $Output = & pwsh -NoProfile -File $script:ScriptPath -RepoRoot $RepositoryPath `
            -PrivateTerm $PrivateEndpoint -ScanFile $ArtifactPath -FailOnFind 2>&1

        $LASTEXITCODE | Should -Be 1
        ($Output -join ' ') | Should -Not -Match 'private-team|packages\.example\.com'
        ($Output -join ' ') | Should -Match 'high-confidence: 1'
    }

    It 'Fails the process when an explicitly selected generated file is missing' {
        $RepositoryPath = Join-Path $TestDrive 'missing-artifact'
        Initialize-TestRepository -Path $RepositoryPath
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content 'Public content.'

        & pwsh -NoProfile -File $script:ScriptPath -RepoRoot $RepositoryPath `
            -ScanFile 'missing.html' -FailOnFind *> $null

        $LASTEXITCODE | Should -Be 1
    }

    It 'Returns exit code 1 for FailOnFind when a seeded value is tracked' {
        $RepositoryPath = Join-Path $TestDrive 'fail-on-find'
        Initialize-TestRepository -Path $RepositoryPath -IncludeSeedFile
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content 'private.invalid'

        & pwsh -NoProfile -File $script:ScriptPath `
            -RepoRoot $RepositoryPath `
            -SeedFile appsettings.Local.json `
            -FailOnFind *> $null

        $LASTEXITCODE | Should -Be 1
    }

    It 'Returns exit code 0 for FailOnFind when findings are heuristic only' {
        $RepositoryPath = Join-Path $TestDrive 'pass-on-heuristic'
        Initialize-TestRepository -Path $RepositoryPath
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content 'user@sample.invalid'

        & pwsh -NoProfile -File $script:ScriptPath `
            -RepoRoot $RepositoryPath `
            -FailOnFind *> $null

        $LASTEXITCODE | Should -Be 0
    }

    It 'Returns exit code 1 for FailOnFind when a user-profile path is tracked' {
        $RepositoryPath = Join-Path $TestDrive 'fail-on-user-profile-path'
        Initialize-TestRepository -Path $RepositoryPath
        $UserPath = 'C:' + '\Users\' + 'sample-user\source\repository'
        Add-TestTrackedFile -RepositoryPath $RepositoryPath -Content $UserPath

        & pwsh -NoProfile -File $script:ScriptPath `
            -RepoRoot $RepositoryPath `
            -FailOnFind *> $null

        $LASTEXITCODE | Should -Be 1
    }
}
