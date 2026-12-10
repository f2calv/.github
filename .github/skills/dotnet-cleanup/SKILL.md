---
name: dotnet-cleanup
description: 'Inventory and classify .NET projects before naming/folder changes; audit C# type layout, naming, constructors, ILogger templates and IDE/CA diagnostics. Use for project-role inventories, distinguishing test suites from test-support libraries and integration hosts, source cleanup or convention drift. .editorconfig rule changes belong to tooling-editorconfig.'
argument-hint: 'mode={audit|fix-logging|format} repository=<path> [audit={Layout|Naming|Constructors|Logging}]'
compatibility: 'Requires PowerShell 7.6 and git. Formatter mode also requires the repository .NET SDK and restored projects.'
---

# .NET Cleanup

Before running bundled PowerShell scripts, follow the [runtime preflight](../skill-library/references/powershell-runtime.md).

Audit and repair measured C# convention drift without mixing mechanical cleanup with behavioral
changes. The shared C# and .NET instructions remain authoritative; this skill supplies repeatable
discovery and narrowly scoped fixes.

## Modes

| Mode | Script | Behavior |
| --- | --- | --- |
| `inventory` | `scripts/Get-DotNetProjectInventory.ps1` | Read-only project-purpose candidates with declarations, references, source signals and review flags; no renames |
| `audit` | `scripts/Test-DotNetSourceConventions.ps1` | Read-only tracked-source audit for layout, naming, constructors and logging templates |
| `fix-logging` | `scripts/Set-DotNetLogTemplateCasing.ps1` | Opt-in casing repair for single-line ILogger templates; supports `-Check` and `-WhatIf` |
| `format` | `scripts/Invoke-DotNetFormatDiagnostics.ps1` | Runs one IDE or CA diagnostic family project by project; supports `-Check` and `-WhatIf` |

## Audit Workflow

Use the [findings and fixes example](./examples/findings-and-fixes.md) for a real audit finding,
valid layout exceptions, an exact logging repair and a deliberately unhandled interpolation case.

1. Resolve the explicit Git repository root. Never infer a repository by scanning parent folders.
2. Read its repository instructions and dirty-worktree state. Preserve unrelated changes.
3. Run a read-only audit first:

   ```powershell
   pwsh ./.github/skills/dotnet-cleanup/scripts/Test-DotNetSourceConventions.ps1 `
     -RepositoryPath <repository-root>
   ```

4. Use `-Audit Layout`, `Naming`, `Constructors`, or `Logging` to narrow the report.
5. Add `-FailOnFindings` only for a deliberate gate. Generated files and EF migrations are excluded
   unless `-IncludeGenerated` is supplied.
6. Group fixes by rule and ownership area. Keep structural moves separate from broad formatting.
7. Re-run the same audit, `git diff --check`, focused builds/tests with approval, then the repository
   privacy gate when public.

## Project Purpose Before Naming

Use the [project inventory guide](./references/project-inventory.md) before consolidating project
filenames, containing folders, namespaces or assembly/package identities. An executable xUnit
project is still a test suite; a `.Testing` library can be a reusable fake provider rather than a
test application. `GenericHost` is a name, not proof that a project is an integration-test harness.

Inventory only explicit repository roots, including tooling repositories with nested .NET examples.
Keep the report local when the workspace contains private repositories. Classifications are
evidence-backed candidates for human review, not a mandate to rename.

## Layout Contract

The [type layout reference](references/type-layout.md) holds the full convention; the audit checks:

- One top-level type per matching file.
- Nested types may share their containing type's file.
- `_Enums.cs` may contain multiple enums and no other type kind.
- `_*Config.cs` may group a configuration root with directly related configuration types.
- Generic filenames use braces, for example `Widget{TKey,TValue}.cs`.
- Partial implementation suffixes such as `Widget.Logging.cs` match `Widget`.

The layout audit distinguishes top-level declarations from nested declarations by masked brace depth;
it does not flag nested test doubles.

The script does not yet check folder placement, so review these by hand during a layout pass:
interfaces under `Abstractions` named for their role rather than an implementing class, DI-registered
types under `Services`, extension classes under
`Extensions` named after the extended type, DTOs, options and configuration records under `Models`,
and interfaces with a single implementation that meet none of the exceptions in the shared C#
instructions.

## Logging Fix

Preview or gate before writing:

```powershell
pwsh ./.github/skills/dotnet-cleanup/scripts/Set-DotNetLogTemplateCasing.ps1 `
  -RepositoryPath <repository-root> -WhatIf
pwsh ./.github/skills/dotnet-cleanup/scripts/Set-DotNetLogTemplateCasing.ps1 `
  -RepositoryPath <repository-root> -Check
```

The fixer changes lowercase structured-template names only. It skips interpolated strings and never
renames C# symbols. Review every resulting template/argument pair.

## Formatter Diagnostics

Route IDE and CA diagnostics separately:

```powershell
pwsh ./.github/skills/dotnet-cleanup/scripts/Invoke-DotNetFormatDiagnostics.ps1 `
  -RepositoryPath <repository-root> -Diagnostic IDE0040 -Check
pwsh ./.github/skills/dotnet-cleanup/scripts/Invoke-DotNetFormatDiagnostics.ps1 `
  -RepositoryPath <repository-root> -Diagnostic CA1859,CA1861
```

Never run solution-wide automatic fixes. The formatter wrapper intentionally invokes each tracked
project separately to avoid multi-target rewrite conflicts.

## Boundaries

- Dead private members remain build-enforced through IDE0051/IDE0052; do not duplicate Roslyn.
- Package consolidation belongs to dependency/release workflows, not source cleanup.
- Parallel-loop triage belongs to the `dotnet-performance` skill and requires measurement.
- Regex-based audits are discovery aids. Use language-server references and compiler validation before
  renaming symbols or deleting code.

## Maintaining This Skill

- A recurring code-quality issue not yet covered: add or expand the narrowest audit or fix script,
  a synthetic Pester regression for the finding and its false-positive boundary, and the workflow
  and coverage list, in the same change.
- Analyzer IDs and severities as the shared `.editorconfig` profile promotes diagnostics.
- Keep repository-specific incidents and domain rules out of the central skill.
- Exercise the documented snippets through the existing audit/fixer functions; a skipped source
  shape or clean regex report is not proof of compilation or logging-contract correctness.
- Keep project classification precedence and its false-positive tests aligned when new SDK,
  runner, support-library or test-host shapes appear. Preserve the separation between static
  evidence and evaluated build/deployment intent.

## Tests

```powershell
pwsh ./.github/skills/dotnet-cleanup/scripts/Invoke-Tests.ps1
```

The Pester suite is pinned to 5.7.1 and covers exceptions, nested types, naming, constructors,
logging fixes, `-WhatIf`, and idempotency.
