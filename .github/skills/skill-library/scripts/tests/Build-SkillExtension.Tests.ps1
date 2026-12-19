#Requires -Version 7.6
#Requires -Modules @{ ModuleName = 'Pester'; RequiredVersion = '5.7.1' }

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot 'SkillLibraryFixture.psm1') -Force
    $Script = Join-Path $PSScriptRoot '../Build-SkillExtension.ps1'
}

Describe 'Build-SkillExtension' -Tag 'Unit' {
    BeforeEach {
        $Repo = New-SkillFixture $TestDrive
        $Out = Join-Path $TestDrive ([guid]::NewGuid())
    }

    It 'builds only the requested skills' {
        $Result = & $Script -RepoRoot $Repo -Id beta, gamma -OutputDirectory $Out
        $Result.Id | Should -Be @('beta', 'gamma')
        (Get-ChildItem $Out).Name | Should -Be @('beta-1.0.0.zip', 'gamma-1.0.0.zip')
    }

    It 'writes a local catalog pointing at the built archives' {
        $Result = & $Script -RepoRoot $Repo -OutputDirectory $Out -CatalogBaseUrl 'http://localhost:8765/'
        $Catalog = Get-Content -Raw (Join-Path $Out 'catalog.json') | ConvertFrom-Json -AsHashtable
        $Catalog.extensions.Keys | Sort-Object | Should -Be @('alpha', 'beta', 'gamma')
        $Catalog.extensions['alpha'].download_url | Should -Be 'http://localhost:8765/alpha-1.0.0.zip'
        $Catalog.extensions['alpha'].sha256 | Should -Be ($Result | Where-Object Id -eq 'alpha').Sha256
        $Catalog.extensions['alpha'].tags | Should -Be @('architecture')
    }

    It 'also builds Agent Plugin archives when asked' {
        & $Script -RepoRoot $Repo -Id beta -OutputDirectory $Out -AgentPlugin -CatalogBaseUrl 'http://localhost:8765' | Out-Null
        (Get-ChildItem $Out -Filter '*.zip').Name | Should -Be @('beta-1.0.0-plugin.zip', 'beta-1.0.0.zip')
        $Catalog = Get-Content -Raw (Join-Path $Out 'catalog.json') | ConvertFrom-Json -AsHashtable
        $Catalog.extensions['beta'].skill_library.agent_plugin.download_url | Should -Be 'http://localhost:8765/beta-1.0.0-plugin.zip'
    }

    It 'bundles a shared runtime reference without requiring the authoring skill' {
        $guide = '.github/skills/gamma/references/powershell-runtime.md'
        Write-FixtureText $Repo $guide "# Runtime`nInstall the supported runtime with consent.`n"
        Write-FixtureSkill $Repo 'beta' "version: 1.0.0`nrelated:`n  - id: gamma`n    reason: Runtime setup guidance.`nexternalFiles:`n  - $guide`n" `
            '[Runtime setup](../gamma/references/powershell-runtime.md)'
        Invoke-FixtureGit $Repo add -A
        Invoke-FixtureGit $Repo commit -q -m 'Add shared runtime reference'

        $result = & $Script -RepoRoot $Repo -Id beta -OutputDirectory $Out -AgentPlugin
        @($result.Id | Sort-Object -Unique) | Should -Be @('beta')
        $extensionRoot = Join-Path $TestDrive 'runtime-extension'
        $pluginRoot = Join-Path $TestDrive 'runtime-plugin'
        Expand-Archive -LiteralPath (Join-Path $Out 'beta-1.0.0.zip') -DestinationPath $extensionRoot
        Expand-Archive -LiteralPath (Join-Path $Out 'beta-1.0.0-plugin.zip') -DestinationPath $pluginRoot
        Join-Path $extensionRoot "resources/$guide" | Should -Exist
        Join-Path $pluginRoot 'skills/gamma/references/powershell-runtime.md' | Should -Exist
        Join-Path $pluginRoot 'skills/gamma/SKILL.md' | Should -Not -Exist
        $manifest = Get-Content -LiteralPath (Join-Path $pluginRoot 'plugin.json') -Raw | ConvertFrom-Json -AsHashtable
        $manifest.extensions['dev.test.skill-library'].required | Should -BeNullOrEmpty
    }

    It 'rejects an unknown skill' {
        { & $Script -RepoRoot $Repo -Id missing -OutputDirectory $Out } | Should -Throw '*Unknown component: missing*'
    }

    It 'rejects invalid metadata before building' {
        Write-FixtureText $Repo '.github/skills/beta/skill.metadata.yaml' "version: nope`n"
        { & $Script -RepoRoot $Repo -OutputDirectory $Out } | Should -Throw '*Invalid skill metadata*'
    }
}
