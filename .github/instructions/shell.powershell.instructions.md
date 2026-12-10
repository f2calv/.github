---
description: 'PowerShell scripting conventions for structure, strict mode, error handling and secret safety.'
applyTo: '**/*.ps1,**/*.psm1,**/*.psd1'
---

# PowerShell Scripts

## Structure

- **Shebang**: Open every `.ps1` with `#!/usr/bin/env pwsh` so the script is portable to Linux and macOS. Omit it from `.psm1` and `.psd1`.
- **Version requirement**: Follow the shebang with `#Requires -Version 7.6`. Windows PowerShell 5.1 is not a target.
- **Runtime setup**: Before invoking scripts, follow the [PowerShell runtime preflight](../skills/skill-library/references/powershell-runtime.md). Prefer one portable implementation; add another language only for a demonstrated consumer, with parity tests.
- **Comment-based help**: Every non-trivial script needs `.SYNOPSIS`, `.DESCRIPTION`, one `.PARAMETER` per parameter, at least one `.EXAMPLE`, and `.NOTES` where preconditions such as credential scopes apply.
- **CmdletBinding and typed parameters**: Declare `[CmdletBinding()]` and a typed `param()` block. Add `SupportsShouldProcess` to any script that writes to a remote system, and gate every write behind `$PSCmdlet.ShouldProcess(...)` so `-WhatIf` is honest.
- **Location**: Place scripts in the dot-prefixed `.scripts/` folder at the repository root. Top-level developer entry points invoked directly by name, such as `build.ps1` and `clean.ps1`, live at the repository root instead, and have a matching `.sh` sibling where the task is not Windows-specific.
- **Naming**: `Verb-Noun.ps1` using an approved verb. Check with `Get-Verb`. `Set-` is the correct verb for a create-or-update, not `New-`.
- **Regions**: Group logical sections with `#region` / `#endregion`.
- **Invocation guard**: Wrap main execution in `if ($MyInvocation.InvocationName -ne '.')` so the script can be dot-sourced by a test without running.

## Strict Mode

- **Require `Set-StrictMode -Version 3.0`** immediately after `$ErrorActionPreference`. It catches uninitialised variables, missing properties, missing hashtable keys, and array indexes past the end.
  Member enumeration on a possibly empty array, such as `@($Items).FullName`, then throws; project with `ForEach-Object FullName` instead.
  `(@() | Measure-Object X -Sum).Sum` throws for the same reason; sum with a `foreach` loop when the input may be empty.
- **Pin the number; never use `Latest`.** `Latest` is a moving target that silently adopts new rules when the PowerShell version changes, so a script that passes today can fail on a runner with a newer build. In PowerShell 7.6 the two are behaviourally identical, which is precisely why pinning costs nothing.
- Versions above `3.0` are accepted by the parameter but define no additional checks. `3.0` is the strictest meaningful level.
- Strict mode makes property access on loosely shaped JSON throw. Guard it with `ContainsKey()` on a hashtable, or `PSObject.Properties.Name -contains` on an object, rather than relaxing the mode.
- Do not use member-access enumeration (`$items.Key`) over a collection of hashtables. Under strict
  mode, older PowerShell builds on CI runners throw where 7.6 passes locally. Enumerate explicitly:
  `$items | ForEach-Object { $_['Key'] }`.

## Error Handling

- Set `$ErrorActionPreference = 'Stop'` immediately after the `param()` block.
- Set `$PSNativeCommandUseErrorActionPreference = $false` before invoking a native command whose own exit code reporting is sufficient.
- Wrap main execution in `try` / `catch`, and exit with an explicit code: `0` on success, `1` on failure.
- `throw` for validation failures inside a function; `Write-Error -ErrorAction Continue` in a top-level catch before exiting.
- Fail with a message that names the operation and the remedy. An HTTP status alone is not diagnosable.
- Remove process-local environment variables through the `Env:` provider when absence is required;
  passing `$null` to a .NET string environment API can become an empty value. For child tools,
  distinguish an absent setting from an empty one, or supply the approved explicit value.

## Arrays and Shapes

- Resolve one native executable with `Get-Command -CommandType Application -TotalCount 1`.
  Multiple matching PATH entries can otherwise turn `.Source` into an array instead of a process filename.
- **Wrap in `@()` whenever a collection leaves an `if`, `switch`, or `foreach`.** A single-element array collapses to a bare object on assignment, which silently serialises as an object instead of an array and is rejected by REST APIs as an empty collection.
- Wrap native command output in `@()` before indexing or counting it. One line of output is a bare
  string, so `[0]` returns its first character and `.Count` is misleading.
- A function that returns an array with the unary comma (`return , $items`) already preserves it;
  assign or return the call directly. Wrapping that call in `@()` nests the array, so an empty result
  counts as one element.
- Type a parameter that must be a collection as `[array]` or `[object[]]`.
- Do not assume a REST response shape. Handle both a bare array and a `count`/`value` envelope.
- `ConvertFrom-Json` can materialize ISO timestamps as `DateTime`. Convert typed timestamps directly
  to `DateTimeOffset`; do not stringify and reparse them through the current culture.

## Testing

- Test with Pester 5.7.1, in `<ScriptName>.Tests.ps1` files in an adjacent `tests/` directory.
- Before creating a non-trivial script, or changing one without tests, ask with a graphical question
  whether to include Pester tests, stating what they would exercise.
- When a script already has tests, update or extend them with every behaviour change without asking;
  still ask before running them.
- The `scripting-tests` skill's [Pester reference](../skills/scripting-tests/references/pester.md)
  holds the layout, fakes, runner and CI procedure.

## Secrets

- Accept credentials as `[securestring]`, or read them from an environment variable or git-ignored `.env`. Never accept a plain-text credential as a defaulted parameter.
- Never write a credential, an `Authorization` header, or a value derived from either to any stream, including verbose and debug output.
- Pass credentials to native CLIs through their environment variables, such as `AZURE_STORAGE_KEY`, never as arguments. On Windows `az` is a `.cmd` wrapper: when an argument containing `[`, `?`, quotes or other characters breaks `cmd.exe` parsing, it echoes the whole command line, secret included. Filter CLI output in PowerShell rather than with complex `--query` expressions on such calls.
- Strip the query string before including a Uri in an error message.
- Never commit a populated `.env`. Ship a `.env.example` documenting each variable instead.

## Local PowerShell Data

- Use a gitignored `.psd1` file for private, machine-specific non-credential configuration such as
  local repository paths, private repository names, manifest paths, environment names, and feature
  switches. PowerShell data files are plaintext; credentials still belong in a secret store,
  environment variable, or another approved credential provider.
- Load local data with `Import-PowerShellDataFile`, never by dot-sourcing it. Data files must contain
  declarations only and must not execute code.
- Treat explicit command-line parameters as higher precedence than `.psd1` values. Apply local data
  only when the caller did not bind the corresponding parameter.
- Validate every recognized key and reject or ignore unknown keys deliberately. Never print the full
  imported hashtable because it can disclose private topology.
- Commit a matching `.psd1.example` with synthetic placeholders and the complete supported key set,
  and add the populated filename to `.gitignore` in the same change.

## Output

- A script whose stdout is consumed by another process, such as an MCP server host, must write nothing to stdout. Send diagnostics to stderr with `[Console]::Error.WriteLine(...)`.
- Otherwise use `Write-Host` for progress, `Write-Verbose` for detail, and `Write-Warning` for recoverable problems.
- Do not use emoji in script output.
