---
name: dotnet-test-platform
description: 'Configure, migrate, or troubleshoot .NET tests on Microsoft.Testing.Platform and xUnit v3: global.json runner selection, test project properties, VSTest package removal, dotnet test command syntax, filters, coverage, and CI workflow or VS Code task test steps. Use when a test project, its runner or its CI test step changes or fails.'
argument-hint: '[scope=repository|workflow] [mode={audit|migrate|update}]'
---

# .NET Test Platform

Before running bundled PowerShell scripts, follow the [runtime preflight](../skill-library/references/powershell-runtime.md).

Every .NET repository is forward-only on `Microsoft.Testing.Platform` (MTP) with xUnit v3. Use this
workflow when adding the first test project, migrating from VSTest, or authoring `dotnet test` steps
in workflows, composite actions or `.vscode/tasks.json`. Test structure, naming and assertion rules
remain in the shared testing instructions; the
[integration test setup](references/integration-test-setup.md) covers `TestBase`, configuration and
credentials.
Read [test authoring details](references/test-authoring.md) for the layout diagram, host/component
fixture failures or the test-project README checklist.

Never run tests without explicit user approval; they may be integration tests needing credentials
or external services.

For credential-free approval, inspect the selected test sources and fixtures before choosing a
filter. Excluding `Category=Integration` does not prove offline scope: unlabelled cases can still
call Redis, storage or other services. Select verified offline classes or methods; an unexpected
connection failure does not authorize starting a service or expanding the approved scope.

## Required Configuration

Use the [minimal MTP worked example](./examples/minimal-mtp.md) to see the complete configuration,
central packages, solution entry, three-case test and matching commands together. Merge its settings
into the target repository rather than copying over existing policy.

- Select MTP in the root `global.json` of every .NET repository, including repositories without
  tests yet, so the first test project is MTP-native rather than silently inheriting VSTest:

  ```json
  {
      "test": {
          "runner": "Microsoft.Testing.Platform"
      }
  }
  ```

- Reference `xunit.v3` and, when coverage is required, `Microsoft.Testing.Extensions.CodeCoverage`.
  Remove `xunit`, `xunit.runner.visualstudio`, `Microsoft.NET.Test.Sdk`, `coverlet.collector` and
  other VSTest-era packages.
- Configure xUnit v3 test projects as MTP executables with `OutputType=Exe`, `IsTestProject=true`,
  `UseMicrosoftTestingPlatformRunner=true` and `TestingPlatformDotnetTestSupport=true`.

## Command Syntax

Follow the [native MTP syntax and filter rules](references/command-syntax.md) before constructing a command. Run from the intended `global.json` root; use `--project` or `--solution`, no legacy separator or VSTest flags. Verify fully qualified selectors, intersection/union semantics and nonzero discovery/execution counts.

## Workflows and Actions

Apply the [test classification rules](../../instructions/dotnet.testing.instructions.md#integration-tests).
Use `--filter-not-trait Category=Live` for the default selection, not a folder or namespace filter.
Use `--filter-trait Category=Integration --filter-not-trait Category=Live` for local integration
coverage. Review actual dependency and opt-in boundaries before broadening a selection.

Run the read-only source audit before changing workflow filters:

```powershell
& ./.github/skills/dotnet-test-platform/scripts/Test-DotNetTestConventions.ps1 -RepositoryPath .
```

Add `-FailOnFindings` to use it as a gate. Its findings are source heuristics, not a substitute for
inspecting fixtures or checking the runner's discovered selection.

Large in-process host suites can exhaust Linux inotify instances. Pass the native runner option
`--environment DOTNET_USE_POLLING_FILE_WATCHER=1` when needed; verify the same selected cases pass
without privileged host changes or test exclusions.

- Shared workflows and actions require the MTP selection and fail with an actionable error when it
  is absent.
- Do not retain VSTest detection, fallback command lines or dual coverage pipelines.

## Migration Workflow

1. Inventory `global.json`, every test project, `Directory.Packages.props`, workflows, composite
   actions and `.vscode/tasks.json` for VSTest packages, properties and command lines.
2. Add the `global.json` runner selection, swap packages centrally and set the project properties.
3. Rewrite every command line to the native syntax above, including filters and coverage.
4. Before changing runners, verify console-output visibility and `ITestOutputHelper` behaviour
   against the repository's exact SDK, xUnit and test-platform versions. Quiet output is easily
   misread as no execution. Do not remove `ITestOutputHelper` or swap runners on the strength of an
   unverified limitation.
5. With approval, run the suite and record the commands, verbosity, discovered-test counts,
   passed/failed/skipped totals and observed output behaviour.

## Reporting

Report the files changed, packages removed and added, command lines rewritten, and the recorded
test evidence, listing any checks not run.

## Maintaining This Skill

- .NET SDK and Microsoft.Testing.Platform command syntax, filters and coverage flags.
- xUnit v3 and runner package versions, and CI or VS Code task steps that drift from them.
- Rebuild and run the worked example when its package snapshot or command syntax changes; verify
  nonzero test counts and an actual coverage artifact rather than exit status alone.
