# PowerShell Runtime Setup

Read before running bundled PowerShell scripts when the runtime or execution environment is
unverified. These scripts require PowerShell 7.6 or later on a supported Windows, Linux or macOS
host. Reading guidance and using non-PowerShell tools do not require PowerShell.

## Preflight In The Actual Environment

Check inside the shell, WSL distribution, remote host or container where the script will execute.
A Windows installation or VS Code PowerShell extension does not provide Linux-native `pwsh` in WSL.
Use Linux-native PowerShell there; do not silently substitute Windows `pwsh.exe`, which changes
filesystem paths, native tools, credentials and process behavior.

From Bash on Linux, WSL or macOS:

```bash
command -v pwsh
pwsh -NoLogo -NoProfile -NonInteractive -Command '
  if ($PSVersionTable.PSVersion -lt [version]"7.6" -or $PSVersionTable.PSVersion.PreReleaseLabel) {
    [Console]::Error.WriteLine("A stable PowerShell 7.6 or later is required.")
    exit 1
  }
  $PSVersionTable | Select-Object PSVersion, OS, Platform
'
```

Stop if either command fails. Confirm the reported OS matches the intended environment; for WSL,
it must be Linux. In an existing PowerShell session, run the same version/OS check directly and
resolve `Get-Command pwsh -CommandType Application -TotalCount 1` before launching a child process.
On shared hosts, coordinate package changes so the runtime is not replaced during execution.
Recheck the runtime version after validation; if it changed, rerun affected checks in a fresh process.

## Missing Or Unsupported Runtime

1. Explain which operation needs PowerShell and what cannot be verified without it.
2. Detect the OS, distribution/version and CPU architecture before selecting an installation.
   On Linux inspect `/etc/os-release` and `uname -m`; do not assume every WSL distribution is Ubuntu.
3. Offer the user a yes/no installation choice. Describe the source, installation scope, required
   elevated privileges and any package-repository changes before requesting consent.
4. If declined, continue only independent work. Report the affected script, generation or check as
   blocked, not passed. Do not hand-assemble generated files, translate scripts ad hoc or use a
   weaker check as an equivalent.
5. After an approved installation, repeat the preflight, then invoke the original script.
   Installation approval does not authorize tests, remote operations or other missing tools.

## Installation Choices

Use the latest serviced stable PowerShell 7.6 LTS release, or a later supported stable release
meeting the script minimum. Never select a preview to satisfy a production prerequisite.
Follow Microsoft's [support lifecycle](https://learn.microsoft.com/powershell/scripting/install/powershell-support-lifecycle)
and current platform instructions rather than copying a stale patch-version download URL.

| Environment | Preferred route | Alternative |
| --- | --- | --- |
| Ubuntu or Debian, including WSL | Microsoft's signed package repository for the detected supported distribution | Official package or binary archive |
| Other Linux | Microsoft's [Linux installation guide](https://learn.microsoft.com/powershell/scripting/install/linux-overview) for the actual distribution and architecture | Official binary archive on a compatible supported host |
| macOS | Microsoft's [macOS installation guide](https://learn.microsoft.com/powershell/scripting/install/install-powershell-on-macos), using the supported Homebrew cask or official package | Official binary archive |
| Windows | Microsoft's [Windows installation guide](https://learn.microsoft.com/powershell/scripting/install/install-powershell-on-windows), using WinGet or the official installer | Official ZIP archive |

For [Ubuntu](https://learn.microsoft.com/powershell/scripting/install/install-ubuntu) and
[Debian](https://learn.microsoft.com/powershell/scripting/install/install-debian), adding Microsoft's
feed changes package sources and can affect .NET package resolution. Inspect the existing .NET
package source first; retain its ownership and apply Microsoft's
[package-mix guidance](https://learn.microsoft.com/dotnet/core/install/linux-package-mixup)
where needed. `apt install powershell` alone is not a universal fresh-Ubuntu installation procedure.

If elevation or a new package feed is unsuitable, offer Microsoft's
[binary archive method](https://learn.microsoft.com/powershell/scripting/install/install-other-linux#binary-archives)
in a user-owned location. It still needs compatible native libraries; review those and obtain
consent before downloading or changing `PATH`. Do not work around an administrator's restrictions.
PowerShell includes its .NET runtime; a .NET SDK and Pester are not prerequisites for ordinary
EditorConfig generation. Install additional tools/modules only when the chosen operation needs them.

## Invoke From Bash

Call the discovered script with an explicit interpreter, using paths native to that environment:

```bash
pwsh -NoLogo -NoProfile -NonInteractive -File "$script_path" \
  -RepositoryPath "$repository_path" -Profile Base -WhatIf
```

This example uses the EditorConfig generator's parameters. For an approved write, remove
`-WhatIf`, then repeat with `-Check` instead. Keep the profile and override inputs identical.
Check every exit code; a preview or an unavailable checker is not successful validation.
Explicit `pwsh -File` does not require the script's executable bit.

## Scope And Portability

- Runtime availability is not proof that every module, native CLI or script is portable.
  Verify operation-specific prerequisites and OS restrictions separately.
- Bash/Python variants of the skill installer install resources; they do not replace the runtime
  required by scripts inside those resources.
- Keep this reference in each consuming skill's `externalFiles`, with `skill-library` declared
  as related. It is bundled directly, so users need not install the authoring skill for this guide.
