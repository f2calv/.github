#Requires -Version 7.6
#Requires -Modules @{ ModuleName = 'Pester'; RequiredVersion = '5.7.1' }

BeforeAll {
    . (Join-Path $PSScriptRoot '../Start-DockerRunner.ps1')
    # Stand-ins so Pester can mock the tools and no test can reach GitHub or an engine.
    function gh { }
    function docker { }
}

Describe 'Start-DockerRunner' -Tag 'Unit' {
    BeforeEach {
        $Runner = @{ Repository = 'example-owner/example-app'; Label = 'example-x64'; Image = 'example.com/runner:1.2.3' }
        $script:RunArguments = @()
        $script:RegistrationInContainer = $null
        Mock Write-Host { }
        Mock gh { $global:LASTEXITCODE = 0; 'PRIVATE' } -ParameterFilter { $args[0] -eq 'repo' }
        Mock gh {
            $global:LASTEXITCODE = 0
            '{"runner":{"id":42},"encoded_jit_config":"synthetic-registration"}'
        } -ParameterFilter { $args -contains 'POST' }
        Mock gh { $global:LASTEXITCODE = 0 } -ParameterFilter { $args -contains 'DELETE' }
        Mock docker { $global:LASTEXITCODE = 0; 'linux' } -ParameterFilter { $args[0] -eq 'info' }
        $script:Cleanup = [Collections.Generic.List[string]]::new()
        Mock docker { $script:Cleanup.Add($args[0]); $global:LASTEXITCODE = 0 } -ParameterFilter { $args[0] -in 'stop', 'rm' }
        Mock docker {
            $script:RunArguments = @($args)
            $script:RegistrationInContainer = $env:ACTIONS_RUNNER_INPUT_JITCONFIG
            $global:LASTEXITCODE = 0
        } -ParameterFilter { $args[0] -eq 'run' }
    }

    It 'serves each job in a fresh container and removes its registration' {
        Start-DockerRunner @Runner -JobCount 2

        Should -Invoke docker -Times 2 -Exactly -ParameterFilter { $args[0] -eq 'run' }
        Should -Invoke gh -Times 2 -Exactly -ParameterFilter {
            $args -contains 'DELETE' -and $args -contains 'repos/example-owner/example-app/actions/runners/42'
        }
    }

    It 'runs unprivileged without host access and keeps the registration off the command line' {
        Start-DockerRunner @Runner

        $Command = $script:RunArguments -join ' '
        $Command | Should -Match '--rm'
        $Command | Should -Match '--cap-drop ALL --security-opt no-new-privileges'
        $Command | Should -Match '--cpus 2 --memory 4g'
        $Command | Should -Not -Match '--privileged|--volume|-v |--mount|docker\.sock|--network'
        $Command | Should -Not -Match 'synthetic-registration'
        $script:RegistrationInContainer | Should -Be 'synthetic-registration'
        Test-Path Env:ACTIONS_RUNNER_INPUT_JITCONFIG | Should -BeFalse
    }

    It 'registers and starts nothing with -WhatIf' {
        Start-DockerRunner @Runner -WhatIf

        Should -Invoke gh -Times 0 -Exactly -ParameterFilter { $args -contains 'POST' }
        Should -Invoke docker -Times 0 -Exactly -ParameterFilter { $args[0] -eq 'run' }
    }

    It 'cleans up and stops when a container fails' {
        Mock docker { $global:LASTEXITCODE = 125 } -ParameterFilter { $args[0] -eq 'run' }

        { Start-DockerRunner @Runner -JobCount 3 } | Should -Throw '*exited with code 125*'

        Should -Invoke docker -Times 1 -Exactly -ParameterFilter { $args[0] -eq 'run' }
        $script:Cleanup | Should -Be @('stop', 'rm') -Because 'a killed runner cannot cancel its job'
        Should -Invoke gh -Times 1 -Exactly -ParameterFilter { $args -contains 'DELETE' }
        Test-Path Env:ACTIONS_RUNNER_INPUT_JITCONFIG | Should -BeFalse
    }

    It 'warns only when a registration is really left behind: <Reply>' -ForEach @(
        @{ Reply = 'gh: Not Found (HTTP 404)'; Warnings = 0 }, @{ Reply = 'gh: Forbidden (HTTP 403)'; Warnings = 1 }
    ) {
        Mock gh { $global:LASTEXITCODE = 1; $Reply } -ParameterFilter { $args -contains 'DELETE' }
        Mock Write-Warning { }

        Start-DockerRunner @Runner

        Should -Invoke Write-Warning -Times $Warnings -Exactly
    }

    It 'handles a public repository with confirmation <Confirmed> and approval policy <Policy>' -ForEach @(
        @{ Confirmed = $false; Policy = 'all_external_contributors'; Expected = '*is public*' }
        @{ Confirmed = $true; Policy = 'first_time_contributors'; Expected = '*Require approval*' }
        @{ Confirmed = $true; Policy = 'all_external_contributors'; Expected = $null }
    ) {
        Mock gh { $global:LASTEXITCODE = 0; 'PUBLIC' } -ParameterFilter { $args[0] -eq 'repo' }
        Mock gh { $global:LASTEXITCODE = 0; $Policy } -ParameterFilter { "$args" -match 'fork-pr-contributor-approval' }

        $Start = { Start-DockerRunner @Runner -AllowPublicRepository:$Confirmed }
        if ($Expected) { $Start | Should -Throw $Expected } else { & $Start }

        Should -Invoke docker -Times ($Expected ? 0 : 1) -Exactly -ParameterFilter { $args[0] -eq 'run' }
        Should -Invoke gh -Times ($Expected ? 0 : 1) -Exactly -ParameterFilter { $args -contains 'POST' }
    }

    It 'rejects <Name> before contacting GitHub' -ForEach @(
        @{ Name = 'a malformed repository'; Change = @{ Repository = 'example-app' }; Expected = '*owner/name*' }
        @{ Name = 'a generic label'; Change = @{ Label = 'self-hosted' }; Expected = '*unique -Label*' }
        @{ Name = 'a floating image'; Change = @{ Image = 'example.com/runner:latest' }; Expected = '*Pin -Image*' }
    ) {
        foreach ($Key in $Change.Keys) { $Runner[$Key] = $Change[$Key] }

        { Start-DockerRunner @Runner } | Should -Throw $Expected

        Should -Invoke gh -Times 0 -Exactly
    }

    It 'refuses Windows container mode' {
        Mock docker { $global:LASTEXITCODE = 0; 'windows' } -ParameterFilter { $args[0] -eq 'info' }

        { Start-DockerRunner @Runner } | Should -Throw '*Linux containers*'
    }
}
