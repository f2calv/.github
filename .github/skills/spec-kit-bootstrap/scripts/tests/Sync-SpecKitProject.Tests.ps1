#Requires -Version 7.6
#Requires -Modules @{ ModuleName = 'Pester'; RequiredVersion = '5.7.1' }

BeforeAll {
    . (Join-Path $PSScriptRoot '../Sync-SpecKitProject.ps1')

    $Marker = 'Everything below is specific to this repository.'

    function New-Project {
        param([string]$Name, [string]$Constitution)
        $Root = Join-Path $TestDrive $Name
        $Memory = Join-Path $Root '.specify' 'memory'
        New-Item -ItemType Directory -Path $Memory -Force | Out-Null
        [IO.File]::WriteAllText((Join-Path $Memory 'constitution.md'), $Constitution)
        $Root
    }

    function Get-Constitution {
        param([string]$Root)
        [IO.File]::ReadAllText((Join-Path $Root '.specify' 'memory' 'constitution.md'))
    }
}

Describe 'Sync-SpecKitProject' -Tag 'Unit' {
    BeforeEach {
        $Templates = Join-Path $TestDrive 'templates'
        New-Item -ItemType Directory -Path $Templates -Force | Out-Null
        [IO.File]::WriteAllText((Join-Path $Templates 'constitution.md'), "# Template`n`n## Shared Principles`n`nNew rule.`n`n$Marker`n`nPlaceholder.`n")
        [IO.File]::WriteAllText((Join-Path $Templates 'spec-template.md'), "# One page`n")
        $Project = New-Project ([guid]::NewGuid()) "# Example`n`n## Shared Principles`n`nOld rule.`n`n$Marker`n`n## Local`n`nKeep me.`n"
        $Override = Join-Path $Project '.specify' 'templates' 'overrides' 'spec-template.md'
    }

    It 'replaces only the shared section and installs the specification template' {
        $Result = Sync-SpecKitProject -Path $Project -TemplateRoot $Templates

        $Result.Status | Should -Be @('Updated', 'Updated')
        Get-Constitution $Project | Should -BeExactly "# Example`n`n## Shared Principles`n`nNew rule.`n`n$Marker`n`n## Local`n`nKeep me.`n"
        [IO.File]::ReadAllText($Override) | Should -BeExactly "# One page`n"
    }

    It 'reports a synchronized project as current, ignoring line endings' {
        Sync-SpecKitProject -Path $Project -TemplateRoot $Templates | Out-Null
        [IO.File]::WriteAllText($Override, "# One page`r`n")

        (Sync-SpecKitProject -Path $Project -TemplateRoot $Templates).Status | Should -Be @('Current', 'Current')
    }

    It 'reports drift without writing when run with <Name>' -ForEach @(
        @{ Name = 'Check'; Options = @{ Check = $true } }
        @{ Name = 'WhatIf'; Options = @{ WhatIf = $true } }
    ) {
        $Before = Get-Constitution $Project

        $Result = Sync-SpecKitProject -Path $Project -TemplateRoot $Templates @Options

        $Result.Status | Should -Be @('Drifted', 'Drifted')
        Get-Constitution $Project | Should -BeExactly $Before
        Test-Path $Override | Should -BeFalse
    }

    It 'writes nothing to any project when one is invalid: <Name>' -ForEach @(
        @{ Name = 'no marker'; Text = "## Shared Principles`n`nLocal text.`n" }
        @{ Name = 'reversed'; Text = "Everything below is specific to this repository.`n## Shared Principles`n" }
        @{ Name = 'duplicate'; Text = "## Shared Principles`n## Shared Principles`nEverything below is specific to this repository.`n" }
    ) {
        $Invalid = New-Project ([guid]::NewGuid()) $Text
        $Before = Get-Constitution $Project

        { Sync-SpecKitProject -Path $Project, $Invalid -TemplateRoot $Templates } | Should -Throw '*needs exactly one*'

        Get-Constitution $Project | Should -BeExactly $Before
        Get-Constitution $Invalid | Should -BeExactly $Text
    }

    It 'exits with <Expected> from a check when the project is <State>' -ForEach @(
        @{ State = 'drifted'; Expected = 1 }, @{ State = 'current'; Expected = 0 }
    ) {
        $Script = Join-Path $PSScriptRoot '../Sync-SpecKitProject.ps1'
        if ($State -eq 'current') { & $Script -Path $Project | Out-Null }

        & $Script -Path $Project -Check | Out-Null

        $LASTEXITCODE | Should -Be $Expected
    }
}
