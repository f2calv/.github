#Requires -Modules @{ ModuleName = 'Pester'; RequiredVersion = '5.7.1' }

BeforeAll {
    $script:ScriptPath = Join-Path $PSScriptRoot '..\Set-RepositoryBaseline.ps1'
    $script:PolicyPath = Join-Path $PSScriptRoot '..\policies\f2calv.json'
    $script:DefaultPolicyPath = Join-Path $PSScriptRoot '..\policies\default.json'
    . $script:ScriptPath
    $script:Policy = Get-Content -Raw -LiteralPath $script:PolicyPath | ConvertFrom-Json -Depth 100
    $script:DefaultPolicy = Get-Content -Raw -LiteralPath $script:DefaultPolicyPath | ConvertFrom-Json -Depth 100

    function ConvertTo-TestGhResponse {
        param(
            [Parameter(Mandatory = $false)]
            [int]$ExitCode = 0,

            [Parameter(Mandatory = $false)]
            [AllowEmptyString()]
            [string]$Output = '',

            [Parameter(Mandatory = $false)]
            [AllowEmptyString()]
            [string]$Error = ''
        )

        [pscustomobject]@{
            ExitCode = $ExitCode
            Output   = $Output
            Error    = $Error
        }
    }

    function ConvertTo-TestRuleset {
        param(
            [Parameter(Mandatory = $true)]
            [string]$RepositoryName,

            [Parameter(Mandatory = $true)]
            [string]$Name,

            [Parameter(Mandatory = $false)]
            [int]$Id = 10,

            [Parameter(Mandatory = $false)]
            [switch]$TerraformRules
        )

        $PolicyRepository = if ($TerraformRules) {
            'f2calv/tf_module_azurerm_example'
        }
        else {
            'f2calv/example'
        }
        $Ruleset = Get-DesiredRuleset `
            -Policy $script:Policy `
            -RepositoryName $PolicyRepository
        $Ruleset.name = $Name
        $Ruleset | Add-Member -NotePropertyName id -NotePropertyValue $Id
        $Ruleset | Add-Member -NotePropertyName source_type -NotePropertyValue 'Repository'
        $Ruleset | Add-Member -NotePropertyName source -NotePropertyValue $RepositoryName
        return $Ruleset
    }
}

Describe 'Resolve-BaselinePolicyPath' -Tag 'Unit' {
    BeforeAll {
        $script:PolicyDirectory = Join-Path $PSScriptRoot '..\policies'
    }

    It 'Selects the owner policy when one exists' {
        Resolve-BaselinePolicyPath -Targets @('F2calv/example') -PolicyDirectory $script:PolicyDirectory |
            Should -Be (Join-Path $script:PolicyDirectory 'f2calv.json')
    }

    It 'Falls back to the default policy for another owner' {
        Resolve-BaselinePolicyPath -Targets @('owner/example') -PolicyDirectory $script:PolicyDirectory |
            Should -Be (Join-Path $script:PolicyDirectory 'default.json')
    }

    It 'Rejects targets that span several owners' {
        { Resolve-BaselinePolicyPath -Targets @('owner/one', 'other/two') -PolicyDirectory $script:PolicyDirectory } |
            Should -Throw '*several owners*'
    }
}

Describe 'Default policy' -Tag 'Unit' {
    It 'Names no repository' {
        Get-Content -Raw -LiteralPath $script:DefaultPolicyPath | Should -Not -Match '"[^"/]+/[^"]+"'
    }

    It 'Adds no status-check rule for a public repository' {
        $Ruleset = Get-DesiredRuleset -Policy $script:DefaultPolicy -RepositoryName 'owner/example' -Visibility public

        @($Ruleset.rules.type) | Should -Be @('deletion', 'non_fast_forward', 'pull_request')
    }
}

Describe 'Get-DesiredRuleset' -Tag 'Unit' {
    It 'Builds the shared ruleset without status checks for a private repository' {
        $Ruleset = Get-DesiredRuleset -Policy $script:Policy -RepositoryName 'f2calv/example'

        @($Ruleset.rules.type) | Should -Be @('deletion', 'non_fast_forward', 'pull_request')
    }

    It 'Requires SonarCloud analysis for a public repository without another override' {
        $Ruleset = Get-DesiredRuleset `
            -Policy $script:Policy `
            -RepositoryName 'f2calv/example' `
            -Visibility public
        $StatusChecks = @($Ruleset.rules | Where-Object type -eq 'required_status_checks')

        $StatusChecks.Count | Should -Be 1
        @($StatusChecks.parameters.required_status_checks.context) | Should -Be @(
            'SonarCloud Code Analysis'
        )
    }

    It 'Preserves CI checks and requires Sonar for analysis-ready public repository <Repository>' -TestCases @(
        @{
            Repository = 'f2calv/CasCap.Api.Voice'
            Expected   = @('lint / lint', 'versioning / gha-release-versioning', 'build')
        }
        @{
            Repository = 'f2calv/agentizr'
            Expected   = @('lint / lint', 'versioning / gha-release-versioning', 'build / app-build-dotnet')
        }
        @{
            Repository = 'f2calv/.github'
            Expected   = @('lint / lint', 'versioning / gha-release-versioning', 'test', 'skill-versions')
        }
        @{
            Repository = 'f2calv/doorbird-rs'
            Expected   = @()
        }
        @{
            Repository = 'f2calv/gha-check-release-exists'
            Expected   = @('lint / lint', 'versioning / gha-release-versioning', 'validate / readme-ref-check')
        }
        @{
            Repository = 'f2calv/gha-workflows'
            Expected   = @('lint / lint', 'versioning / gha-release-versioning', 'validate / readme-ref-check')
        }
        @{
            Repository = 'f2calv/helm-charts'
            Expected   = @('lint / lint', 'release (workload) / versioning / gha-release-versioning', 'integration', 'release (workload) / package / helm-chart-package')
        }
        @{
            Repository = 'f2calv/MakerSpace1'
            Expected   = @()
        }
        @{
            Repository = 'f2calv/playground-gitversion'
            Expected   = @()
        }
        @{
            Repository = 'f2calv/signalizr'
            Expected   = @(
                'lint / lint',
                'versioning / gha-release-versioning',
                'build / app-build-dotnet',
                'image / container-image-result'
            )
        }
        @{
            Repository = 'f2calv/tf_module_azurerm_application_insights'
            Expected   = @('lint / lint', 'versioning / gha-release-versioning', 'validate / terraform validate')
        }
    ) {
        param($Repository, $Expected)

        if ($Repository -notin @('f2calv/doorbird-rs', 'f2calv/MakerSpace1', 'f2calv/playground-gitversion')) {
            $Expected += 'SonarCloud Code Analysis'
        }
        $Ruleset = Get-DesiredRuleset `
            -Policy $script:Policy `
            -RepositoryName $Repository `
            -Visibility public
        $StatusChecks = @($Ruleset.rules | Where-Object type -eq 'required_status_checks')

        $StatusChecks.Count | Should -Be $(if ($Expected.Count -eq 0) { 0 } else { 1 })
        $Actual = if ($StatusChecks.Count -eq 0) {
            @()
        }
        else {
            @($StatusChecks[0].parameters.required_status_checks.context)
        }
        $Actual | Should -Be $Expected
    }

    It 'Adds the approved status checks for a Terraform module repository' {
        $Ruleset = Get-DesiredRuleset `
            -Policy $script:Policy `
            -RepositoryName 'f2calv/tf_module_azurerm_example' `
            -Visibility public
        $StatusChecks = $Ruleset.rules | Where-Object type -eq 'required_status_checks'

        @($StatusChecks.parameters.required_status_checks.context) | Should -Be @(
            'lint / lint',
            'versioning / gha-release-versioning',
            'validate / terraform validate',
            'SonarCloud Code Analysis'
        )
        $StatusChecks.parameters.strict_required_status_checks_policy | Should -BeTrue
        $StatusChecks.parameters.do_not_enforce_on_create | Should -BeFalse
    }

    It 'Requires SonarCloud alongside Agentizr CI checks after its exclusion is removed' {
        $Policy = $script:Policy | ConvertTo-Json -Depth 100 | ConvertFrom-Json -Depth 100
        $Policy.publicRepository.sonarCloudGateExclusions += 'f2calv/agentizr'
        $ExcludedRuleset = Get-DesiredRuleset -Policy $Policy -RepositoryName 'f2calv/agentizr' -Visibility public
        @($ExcludedRuleset.rules | Where-Object type -eq 'required_status_checks')[0].parameters.required_status_checks.context |
            Should -Not -Contain 'SonarCloud Code Analysis'
        $Policy.publicRepository.sonarCloudGateExclusions = @(
            $Policy.publicRepository.sonarCloudGateExclusions | Where-Object { $_ -ne 'f2calv/agentizr' }
        )
        $Ruleset = Get-DesiredRuleset -Policy $Policy -RepositoryName 'f2calv/agentizr' -Visibility public
        $StatusChecks = @($Ruleset.rules | Where-Object type -eq 'required_status_checks')

        $StatusChecks.Count | Should -Be 1
        @($StatusChecks[0].parameters.required_status_checks.context) | Should -Be @(
            'lint / lint',
            'versioning / gha-release-versioning',
            'build / app-build-dotnet',
            'SonarCloud Code Analysis'
        )
        $StatusChecks[0].parameters.strict_required_status_checks_policy | Should -BeTrue
        $StatusChecks[0].parameters.do_not_enforce_on_create | Should -BeFalse
    }

    It 'Adds the approved status checks for <Repository>' -TestCases @(
        ([ordered]@{
            'f2calv/SmartHaus' = 'build / app-build-dotnet'
            'f2calv/redis-dotnet' = 'build / app-build-dotnet'
            'f2calv/CasCap.Api.Example' = 'build'
            'f2calv/yamlizr' = 'build'
            'f2calv/gha-dotnet-nuget' = 'validate / readme-ref-check'
            'f2calv/gha-gitops-manifest-update' = 'validate / readme-ref-check'
            'f2calv/gha-sonarqube-dotnet' = 'validate / readme-ref-check'
            'f2calv/gha-release-versioning' = 'validate / readme-ref-check'
            'f2calv/multi-arch-container-dotnet' = 'app / app-build-dotnet'
            'f2calv/multi-arch-container-go' = 'app / app-build-go'
            'f2calv/multi-arch-container-python' = 'app / app-build-python'
            'f2calv/multi-arch-container-rust' = 'app / app-build-rust'
        }).GetEnumerator() | ForEach-Object {
            @{
                Repository = $_.Key
                Versioning = if ($_.Key -ceq 'f2calv/gha-release-versioning') { 'versioning' } else { 'versioning / gha-release-versioning' }
                Validation = $_.Value
            }
        }
    ) {
        param($Repository, $Versioning, $Validation)

        $Ruleset = Get-DesiredRuleset `
            -Policy $script:Policy `
            -RepositoryName $Repository `
            -Visibility public
        $StatusChecks = @($Ruleset.rules | Where-Object type -eq 'required_status_checks')

        $StatusChecks.Count | Should -Be 1
        @($StatusChecks.parameters.required_status_checks.context) | Should -Be @(
            'lint / lint',
            $Versioning,
            $Validation,
            'SonarCloud Code Analysis'
        )
        $StatusChecks.parameters.strict_required_status_checks_policy | Should -BeTrue
        $StatusChecks.parameters.do_not_enforce_on_create | Should -BeFalse
    }
}

Describe 'Planner frontend gates' -Tag 'Unit' {
    It 'Requires frontend and Sonar checks for the analysis-ready planner' {
        $Ruleset = Get-DesiredRuleset -Policy $script:Policy -RepositoryName 'f2calv/model-railway-planner' -Visibility public
        $StatusChecks = @($Ruleset.rules | Where-Object type -eq 'required_status_checks')
        $StatusChecks.Count | Should -Be 1
        @($StatusChecks[0].parameters.required_status_checks.context) | Should -Be @(
            'lint / lint', 'versioning / gha-release-versioning', 'build / app-build-npm', 'SonarCloud Code Analysis'
        )
        $StatusChecks[0].parameters.strict_required_status_checks_policy | Should -BeTrue
    }
}

Describe 'Test-RulesetMatchesPolicy' -Tag 'Unit' {
    It 'Accepts the canonical ruleset with server-generated response properties' {
        $Expected = Get-DesiredRuleset -Policy $script:Policy -RepositoryName 'f2calv/example'
        $Actual = Copy-JsonObject -InputObject $Expected
        $Actual | Add-Member -NotePropertyName source_type -NotePropertyValue 'Repository'
        $Actual | Add-Member -NotePropertyName source -NotePropertyValue 'f2calv/example'
        $Actual.rules[2].parameters | Add-Member -NotePropertyName required_reviewers -NotePropertyValue @()

        Test-RulesetMatchesPolicy `
            -Actual $Actual `
            -Expected $Expected `
            -RepositoryName 'f2calv/example' | Should -BeTrue
    }

    It 'Rejects a differently named ruleset' {
        $Expected = Get-DesiredRuleset -Policy $script:Policy -RepositoryName 'f2calv/example'
        $Actual = Copy-JsonObject -InputObject $Expected
        $Actual.name = 'default'
        $Actual | Add-Member -NotePropertyName source_type -NotePropertyValue 'Repository'
        $Actual | Add-Member -NotePropertyName source -NotePropertyValue 'f2calv/example'

        Test-RulesetMatchesPolicy `
            -Actual $Actual `
            -Expected $Expected `
            -RepositoryName 'f2calv/example' | Should -BeFalse
    }

    It 'Rejects stale status checks on a normal repository' {
        $Expected = Get-DesiredRuleset -Policy $script:Policy -RepositoryName 'f2calv/example'
        $Actual = Get-DesiredRuleset `
            -Policy $script:Policy `
            -RepositoryName 'f2calv/tf_module_azurerm_example'
        $Actual.name = $Expected.name
        $Actual | Add-Member -NotePropertyName source_type -NotePropertyValue 'Repository'
        $Actual | Add-Member -NotePropertyName source -NotePropertyValue 'f2calv/example'

        Test-RulesetMatchesPolicy `
            -Actual $Actual `
            -Expected $Expected `
            -RepositoryName 'f2calv/example' | Should -BeFalse
    }

    It 'Rejects a Terraform module ruleset without the approved status checks' {
        $Expected = Get-DesiredRuleset `
            -Policy $script:Policy `
            -RepositoryName 'f2calv/tf_module_azurerm_example'
        $Actual = Get-DesiredRuleset -Policy $script:Policy -RepositoryName 'f2calv/example'
        $Actual | Add-Member -NotePropertyName source_type -NotePropertyValue 'Repository'
        $Actual | Add-Member -NotePropertyName source -NotePropertyValue 'f2calv/tf_module_azurerm_example'

        Test-RulesetMatchesPolicy `
            -Actual $Actual `
            -Expected $Expected `
            -RepositoryName 'f2calv/tf_module_azurerm_example' | Should -BeFalse
    }
}

Describe 'Test-AutomatedSecurityFixesEnabled' -Tag 'Unit' {
    It 'Accepts the current GitHub enabled response' {
        $Response = ConvertTo-TestGhResponse -Output '{"enabled":true,"paused":false}'

        Test-AutomatedSecurityFixesEnabled -Response $Response | Should -BeTrue
    }

    It 'Rejects the GitHub disabled response' {
        $Response = ConvertTo-TestGhResponse -ExitCode 1 -Error 'HTTP 404'

        Test-AutomatedSecurityFixesEnabled -Response $Response | Should -BeFalse
    }
}

Describe 'Resolve-DefaultBranchRuleset' -Tag 'Unit' {
    BeforeEach {
        $script:RepositoryName = 'f2calv/example'
        $script:RepositoryPath = 'repos/f2calv/example'
        $script:UpdatedRuleset = $null
        $script:MutationBody = $null
    }

    It 'Reports a historical ruleset as drift during audit' {
        $Historical = ConvertTo-TestRuleset `
            -RepositoryName $script:RepositoryName `
            -Name 'default'

        Mock Invoke-GhCommand {
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets?includes_parents=false&per_page=100") {
                return ConvertTo-TestGhResponse -Output (@(@{ id = 10 }) | ConvertTo-Json)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets/10") {
                return ConvertTo-TestGhResponse -Output ($Historical | ConvertTo-Json -Depth 100)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/branches/main/protection") {
                return ConvertTo-TestGhResponse -ExitCode 1 -Error 'HTTP 404'
            }

            throw "Unexpected GitHub API path: $($Arguments[1])"
        }
        Mock Invoke-GhMutation { throw 'Audit must not mutate GitHub.' }

        $Result = Resolve-DefaultBranchRuleset `
            -RepositoryName $script:RepositoryName `
            -RepositoryPath $script:RepositoryPath `
            -DefaultBranch main `
            -Policy $script:Policy

        $Result.Status | Should -Be 'Drift'
        $Result.Detail | Should -Match 'historical baseline ruleset'
        Should -Invoke Invoke-GhMutation -Times 0 -Exactly
    }

    It 'Renames a historical ruleset and removes stale checks outside Terraform modules' {
        $Historical = ConvertTo-TestRuleset `
            -RepositoryName $script:RepositoryName `
            -Name 'default' `
            -TerraformRules

        Mock Invoke-GhCommand {
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets?includes_parents=false&per_page=100") {
                return ConvertTo-TestGhResponse -Output (@(@{ id = 10 }) | ConvertTo-Json)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets/10") {
                $Ruleset = if ($null -eq $script:UpdatedRuleset) { $Historical } else { $script:UpdatedRuleset }
                return ConvertTo-TestGhResponse -Output ($Ruleset | ConvertTo-Json -Depth 100)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/branches/main/protection") {
                return ConvertTo-TestGhResponse -ExitCode 1 -Error 'HTTP 404'
            }

            throw "Unexpected GitHub API path: $($Arguments[1])"
        }
        Mock Invoke-GhMutation {
            $script:MutationBody = $Body
            $script:UpdatedRuleset = Copy-JsonObject -InputObject $Body
            $script:UpdatedRuleset | Add-Member -NotePropertyName id -NotePropertyValue 10
            $script:UpdatedRuleset | Add-Member -NotePropertyName source_type -NotePropertyValue 'Repository'
            $script:UpdatedRuleset | Add-Member -NotePropertyName source -NotePropertyValue $script:RepositoryName
            return ConvertTo-TestGhResponse -Output ($script:UpdatedRuleset | ConvertTo-Json -Depth 100)
        }

        $Result = Resolve-DefaultBranchRuleset `
            -RepositoryName $script:RepositoryName `
            -RepositoryPath $script:RepositoryPath `
            -DefaultBranch main `
            -Policy $script:Policy `
            -Apply

        $Result.Status | Should -Be 'Changed'
        $script:MutationBody.name | Should -Be 'f2calv repository baseline'
        @($script:MutationBody.rules.type) | Should -Not -Contain 'required_status_checks'
        Should -Invoke Invoke-GhMutation -Times 1 -Exactly -ParameterFilter {
            $Method -eq 'PUT' -and $Path -eq 'repos/f2calv/example/rulesets/10'
        }
    }

    It 'Creates a Terraform ruleset with approved checks before deleting classic protection' {
        $script:RepositoryName = 'f2calv/tf_module_azurerm_example'
        $script:RepositoryPath = 'repos/f2calv/tf_module_azurerm_example'
        $script:ClassicProtectionDeleted = $false

        Mock Invoke-GhCommand {
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets?includes_parents=false&per_page=100") {
                return ConvertTo-TestGhResponse -Output '[]'
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/branches/main/protection") {
                return ConvertTo-TestGhResponse -Output '{}'
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets/20") {
                return ConvertTo-TestGhResponse -Output ($script:UpdatedRuleset | ConvertTo-Json -Depth 100)
            }

            throw "Unexpected GitHub API path: $($Arguments[1])"
        }
        Mock Invoke-GhMutation {
            if ($Method -eq 'POST') {
                $script:MutationBody = $Body
                $script:UpdatedRuleset = Copy-JsonObject -InputObject $Body
                $script:UpdatedRuleset | Add-Member -NotePropertyName id -NotePropertyValue 20
                $script:UpdatedRuleset | Add-Member -NotePropertyName source_type -NotePropertyValue 'Repository'
                $script:UpdatedRuleset | Add-Member -NotePropertyName source -NotePropertyValue $script:RepositoryName
                return ConvertTo-TestGhResponse -Output ($script:UpdatedRuleset | ConvertTo-Json -Depth 100)
            }

            $script:ClassicProtectionDeleted = $true
            return ConvertTo-TestGhResponse
        }

        $Result = Resolve-DefaultBranchRuleset `
            -RepositoryName $script:RepositoryName `
            -RepositoryPath $script:RepositoryPath `
            -DefaultBranch main `
            -Policy $script:Policy `
            -Apply

        $Result.Status | Should -Be 'Changed'
        @($script:MutationBody.rules.type) | Should -Contain 'required_status_checks'
        $script:ClassicProtectionDeleted | Should -BeTrue
        Should -Invoke Invoke-GhMutation -Times 1 -Exactly -ParameterFilter {
            $Method -eq 'DELETE' -and
            $Path -eq 'repos/f2calv/tf_module_azurerm_example/branches/main/protection'
        }
    }

    It 'Retains classic protection when canonical verification fails' {
        Mock Invoke-GhCommand {
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets?includes_parents=false&per_page=100") {
                return ConvertTo-TestGhResponse -Output '[]'
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/branches/main/protection") {
                return ConvertTo-TestGhResponse -Output '{}'
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets/20") {
                $Invalid = ConvertTo-TestRuleset `
                    -RepositoryName $script:RepositoryName `
                    -Name 'wrong-name' `
                    -Id 20
                return ConvertTo-TestGhResponse -Output ($Invalid | ConvertTo-Json -Depth 100)
            }

            throw "Unexpected GitHub API path: $($Arguments[1])"
        }
        Mock Invoke-GhMutation {
            return ConvertTo-TestGhResponse -Output '{"id":20}'
        }

        $Result = Resolve-DefaultBranchRuleset `
            -RepositoryName $script:RepositoryName `
            -RepositoryPath $script:RepositoryPath `
            -DefaultBranch main `
            -Policy $script:Policy `
            -Apply

        $Result.Status | Should -Be 'Failed'
        $Result.Detail | Should -Match 'superseded protection was retained'
        Should -Invoke Invoke-GhMutation -Times 0 -Exactly -ParameterFilter {
            $Method -eq 'DELETE'
        }
    }

    It 'Retains classic protection when the verification API call fails' {
        Mock Invoke-GhCommand {
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets?includes_parents=false&per_page=100") {
                return ConvertTo-TestGhResponse -Output '[]'
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/branches/main/protection") {
                return ConvertTo-TestGhResponse -Output '{}'
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets/20") {
                return ConvertTo-TestGhResponse -ExitCode 1 -Error 'HTTP 503'
            }

            throw "Unexpected GitHub API path: $($Arguments[1])"
        }
        Mock Invoke-GhMutation {
            return ConvertTo-TestGhResponse -Output '{"id":20}'
        }

        $Result = Resolve-DefaultBranchRuleset `
            -RepositoryName $script:RepositoryName `
            -RepositoryPath $script:RepositoryPath `
            -DefaultBranch main `
            -Policy $script:Policy `
            -Apply

        $Result.Status | Should -Be 'Failed'
        $Result.Detail | Should -Match 'superseded protection was retained'
        Should -Invoke Invoke-GhMutation -Times 0 -Exactly -ParameterFilter {
            $Method -eq 'DELETE'
        }
    }

    It 'Does not mutate an already canonical repository' {
        $Canonical = ConvertTo-TestRuleset `
            -RepositoryName $script:RepositoryName `
            -Name 'f2calv repository baseline'

        Mock Invoke-GhCommand {
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets?includes_parents=false&per_page=100") {
                return ConvertTo-TestGhResponse -Output (@(@{ id = 10 }) | ConvertTo-Json)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets/10") {
                return ConvertTo-TestGhResponse -Output ($Canonical | ConvertTo-Json -Depth 100)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/branches/main/protection") {
                return ConvertTo-TestGhResponse -ExitCode 1 -Error 'HTTP 404'
            }

            throw "Unexpected GitHub API path: $($Arguments[1])"
        }
        Mock Invoke-GhMutation { throw 'Compliant repositories must not be mutated.' }

        $Result = Resolve-DefaultBranchRuleset `
            -RepositoryName $script:RepositoryName `
            -RepositoryPath $script:RepositoryPath `
            -DefaultBranch main `
            -Policy $script:Policy `
            -Apply

        $Result.Status | Should -Be 'Compliant'
        Should -Invoke Invoke-GhMutation -Times 0 -Exactly
    }

    It 'Removes classic protection without rewriting a compliant canonical ruleset' {
        $Canonical = ConvertTo-TestRuleset `
            -RepositoryName $script:RepositoryName `
            -Name 'f2calv repository baseline'

        Mock Invoke-GhCommand {
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets?includes_parents=false&per_page=100") {
                return ConvertTo-TestGhResponse -Output (@(@{ id = 10 }) | ConvertTo-Json)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets/10") {
                return ConvertTo-TestGhResponse -Output ($Canonical | ConvertTo-Json -Depth 100)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/branches/main/protection") {
                return ConvertTo-TestGhResponse -Output '{}'
            }

            throw "Unexpected GitHub API path: $($Arguments[1])"
        }
        Mock Invoke-GhMutation { return ConvertTo-TestGhResponse }

        $Result = Resolve-DefaultBranchRuleset `
            -RepositoryName $script:RepositoryName `
            -RepositoryPath $script:RepositoryPath `
            -DefaultBranch main `
            -Policy $script:Policy `
            -Apply

        $Result.Status | Should -Be 'Changed'
        Should -Invoke Invoke-GhMutation -Times 1 -Exactly -ParameterFilter {
            $Method -eq 'DELETE' -and
            $Path -eq 'repos/f2calv/example/branches/main/protection'
        }
        Should -Invoke Invoke-GhMutation -Times 0 -Exactly -ParameterFilter {
            $Method -in @('POST', 'PUT')
        }
    }

    It 'Does not mutate drift when WhatIf is enabled' {
        $Historical = ConvertTo-TestRuleset `
            -RepositoryName $script:RepositoryName `
            -Name 'default'

        Mock Invoke-GhCommand {
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets?includes_parents=false&per_page=100") {
                return ConvertTo-TestGhResponse -Output (@(@{ id = 10 }) | ConvertTo-Json)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets/10") {
                return ConvertTo-TestGhResponse -Output ($Historical | ConvertTo-Json -Depth 100)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/branches/main/protection") {
                return ConvertTo-TestGhResponse -ExitCode 1 -Error 'HTTP 404'
            }

            throw "Unexpected GitHub API path: $($Arguments[1])"
        }
        Mock Invoke-GhMutation { throw 'WhatIf must not mutate GitHub.' }

        $Result = Resolve-DefaultBranchRuleset `
            -RepositoryName $script:RepositoryName `
            -RepositoryPath $script:RepositoryPath `
            -DefaultBranch main `
            -Policy $script:Policy `
            -Apply `
            -WhatIf

        $Result.Status | Should -Be 'WhatIf'
        Should -Invoke Invoke-GhMutation -Times 0 -Exactly
    }

    It 'Creates the canonical ruleset without deleting an unrelated custom ruleset' {
        $Custom = ConvertTo-TestRuleset `
            -RepositoryName $script:RepositoryName `
            -Name 'production deployment policy'
        $Custom.rules += [pscustomobject]@{
            type       = 'required_deployments'
            parameters = [pscustomobject]@{
                required_deployment_environments = @('production')
            }
        }

        Mock Invoke-GhCommand {
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets?includes_parents=false&per_page=100") {
                return ConvertTo-TestGhResponse -Output (@(@{ id = 10 }) | ConvertTo-Json)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets/10") {
                return ConvertTo-TestGhResponse -Output ($Custom | ConvertTo-Json -Depth 100)
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/branches/main/protection") {
                return ConvertTo-TestGhResponse -ExitCode 1 -Error 'HTTP 404'
            }
            if ($Arguments[1] -eq "$script:RepositoryPath/rulesets/20") {
                return ConvertTo-TestGhResponse -Output ($script:UpdatedRuleset | ConvertTo-Json -Depth 100)
            }

            throw "Unexpected GitHub API path: $($Arguments[1])"
        }
        Mock Invoke-GhMutation {
            if ($Method -ne 'POST') {
                throw "Unexpected mutation: $Method $Path"
            }

            $script:UpdatedRuleset = Copy-JsonObject -InputObject $Body
            $script:UpdatedRuleset | Add-Member -NotePropertyName id -NotePropertyValue 20
            $script:UpdatedRuleset | Add-Member -NotePropertyName source_type -NotePropertyValue 'Repository'
            $script:UpdatedRuleset | Add-Member -NotePropertyName source -NotePropertyValue $script:RepositoryName
            return ConvertTo-TestGhResponse -Output ($script:UpdatedRuleset | ConvertTo-Json -Depth 100)
        }

        $Result = Resolve-DefaultBranchRuleset `
            -RepositoryName $script:RepositoryName `
            -RepositoryPath $script:RepositoryPath `
            -DefaultBranch main `
            -Policy $script:Policy `
            -Apply

        $Result.Status | Should -Be 'Changed'
        Should -Invoke Invoke-GhMutation -Times 1 -Exactly -ParameterFilter {
            $Method -eq 'POST' -and $Path -eq 'repos/f2calv/example/rulesets'
        }
        Should -Invoke Invoke-GhMutation -Times 0 -Exactly -ParameterFilter {
            $Method -eq 'DELETE' -and $Path -eq 'repos/f2calv/example/rulesets/10'
        }
    }
}

Describe 'Resolve-ForkPullRequestApproval' -Tag 'Unit' {
    BeforeAll {
        $script:ApprovalPath = 'repos/owner/example/actions/permissions/fork-pr-contributor-approval'
        $script:Desired = @{ RepositoryPath = 'repos/owner/example'; ApprovalPolicy = 'all_external_contributors' }
    }

    It 'Reports <Status> without mutating when the policy is <Current> and options are <Name>' -ForEach @(
        @{ Name = 'Apply'; Options = @{ Apply = $true }; Current = 'all_external_contributors'; Status = 'Compliant' }
        @{ Name = 'Audit'; Options = @{}; Current = 'first_time_contributors'; Status = 'Drift' }
        @{ Name = 'WhatIf'; Options = @{ Apply = $true; WhatIf = $true }; Current = 'first_time_contributors'; Status = 'WhatIf' }
    ) {
        Mock Invoke-GhCommand { ConvertTo-TestGhResponse -Output "{`"approval_policy`":`"$Current`"}" }
        Mock Invoke-GhMutation { throw 'This state must not mutate GitHub.' }

        (Resolve-ForkPullRequestApproval @Desired @Options).Status | Should -Be $Status

        Should -Invoke Invoke-GhMutation -Times 0 -Exactly
    }

    It 'Requires approval for every external contributor when applying drift' {
        Mock Invoke-GhCommand { ConvertTo-TestGhResponse -Output '{"approval_policy":"first_time_contributors"}' }
        Mock Invoke-GhMutation { ConvertTo-TestGhResponse }

        (Resolve-ForkPullRequestApproval @Desired -Apply).Status | Should -Be 'Changed'

        Should -Invoke Invoke-GhMutation -Times 1 -Exactly -ParameterFilter {
            $Method -eq 'PUT' -and $Path -eq $script:ApprovalPath -and $Body.approval_policy -eq 'all_external_contributors'
        }
    }

    It 'Reports a failed read without mutating' {
        Mock Invoke-GhCommand { ConvertTo-TestGhResponse -ExitCode 1 -Error 'Forbidden (HTTP 403)' }
        Mock Invoke-GhMutation { throw 'Failed reads must not mutate GitHub.' }

        (Resolve-ForkPullRequestApproval @Desired -Apply).Status | Should -Be 'Failed'

        Should -Invoke Invoke-GhMutation -Times 0 -Exactly
    }
}

Describe 'Resolve-CodeScanningDefaultSetup' -Tag 'Unit' {
    BeforeAll {
        $script:DefaultSetupPath = 'repos/f2calv/example/code-scanning/default-setup'
    }

    It 'Reports personally owned private repositories as plan-gated without API calls' {
        Mock Invoke-GhCommand { throw 'Unsupported repositories must not query CodeQL setup.' }
        Mock Invoke-GhMutation { throw 'Unsupported repositories must not be mutated.' }
        $RepositoryDetail = [pscustomobject]@{ private = $true; owner = [pscustomobject]@{ type = 'User' } }

        $Result = Resolve-CodeScanningDefaultSetup -RepositoryPath 'repos/owner/example' `
            -Enabled $true -RepositoryDetail $RepositoryDetail -Apply

        $Result.Status | Should -Be 'PlanGated'
        Should -Invoke Invoke-GhCommand -Times 0 -Exactly
        Should -Invoke Invoke-GhMutation -Times 0 -Exactly
    }

    It 'Does not mistake an organization permission failure for personal repository ineligibility' {
        Mock Invoke-GhCommand { ConvertTo-TestGhResponse -ExitCode 1 -Error 'Forbidden (HTTP 403)' }
        Mock Invoke-GhMutation { throw 'Failed reads must not mutate GitHub.' }
        $RepositoryDetail = [pscustomobject]@{ private = $true; owner = [pscustomobject]@{ type = 'Organization' } }

        $Result = Resolve-CodeScanningDefaultSetup -RepositoryPath 'repos/owner/example' `
            -Enabled $true -RepositoryDetail $RepositoryDetail -Apply

        $Result.Status | Should -Be 'Failed'
        Should -Invoke Invoke-GhMutation -Times 0 -Exactly
    }

    It 'Reports a configured repository as compliant without mutating it' {
        Mock Invoke-GhCommand { ConvertTo-TestGhResponse -Output '{"state":"configured","languages":["actions","csharp"]}' }
        Mock Invoke-GhMutation { throw 'Compliant repositories must not be mutated.' }

        $Result = Resolve-CodeScanningDefaultSetup -RepositoryPath 'repos/f2calv/example' -Enabled $true -Apply

        $Result.Status | Should -Be 'Compliant'
        Should -Invoke Invoke-GhCommand -Times 1 -Exactly -ParameterFilter { $Arguments[1] -eq $script:DefaultSetupPath }
    }

    It 'Reports an unconfigured repository as drift during audit' {
        Mock Invoke-GhCommand { ConvertTo-TestGhResponse -Output '{"state":"not-configured"}' }
        Mock Invoke-GhMutation { throw 'Audit must not mutate GitHub.' }

        $Result = Resolve-CodeScanningDefaultSetup -RepositoryPath 'repos/f2calv/example' -Enabled $true

        $Result.Status | Should -Be 'Drift'
        Should -Invoke Invoke-GhMutation -Times 0 -Exactly
    }

    It 'Does not mutate drift when WhatIf is enabled' {
        Mock Invoke-GhCommand { ConvertTo-TestGhResponse -Output '{"state":"not-configured"}' }
        Mock Invoke-GhMutation { throw 'WhatIf must not mutate GitHub.' }

        $Result = Resolve-CodeScanningDefaultSetup -RepositoryPath 'repos/f2calv/example' -Enabled $true -Apply -WhatIf

        $Result.Status | Should -Be 'WhatIf'
        Should -Invoke Invoke-GhMutation -Times 0 -Exactly
    }

    It 'Configures default setup when applying drift' {
        Mock Invoke-GhCommand { ConvertTo-TestGhResponse -Output '{"state":"not-configured"}' }
        Mock Invoke-GhMutation { ConvertTo-TestGhResponse -Output '{"run_id":1}' }

        $Result = Resolve-CodeScanningDefaultSetup -RepositoryPath 'repos/f2calv/example' -Enabled $true -Apply

        $Result.Status | Should -Be 'Changed'
        Should -Invoke Invoke-GhMutation -Times 1 -Exactly -ParameterFilter {
            $Method -eq 'PATCH' -and $Path -eq $script:DefaultSetupPath -and $Body.state -eq 'configured'
        }
    }

    It 'Reports a repository without Advanced Security as plan-gated' {
        Mock Invoke-GhCommand {
            ConvertTo-TestGhResponse -ExitCode 1 -Error 'gh: Advanced Security must be enabled for this repository to use code scanning. (HTTP 403)'
        }
        Mock Invoke-GhMutation { throw 'Plan-gated repositories must not be mutated.' }

        $Result = Resolve-CodeScanningDefaultSetup -RepositoryPath 'repos/f2calv/example' -Enabled $true -Apply

        $Result.Status | Should -Be 'PlanGated'
    }
}
