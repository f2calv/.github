# Shared Governance

Read when adopting Spec Kit, changing a shared principle or checking projects for drift.

## Ownership

| Project file | Owner |
| --- | --- |
| `.specify/memory/constitution.md`, from `## Shared Principles` to `Everything below is specific to this repository.` | [Constitution template](../templates/constitution.md) here, identical everywhere |
| `.specify/memory/constitution.md`, title and everything below that line | The project |
| `.specify/templates/overrides/spec-template.md` | [Specification template](../templates/spec-template.md) here, identical everywhere |

This is the layout repositories already use for `copilot-instructions.md`. The constitution carries
the rules themselves rather than a link, because the generated commands read that file directly and
an unattended run may not have this repository available.

Spec Kit resolves `templates/overrides/` before its core template, so `/speckit-specify` starts from
the short version, and upgrades leave it alone. Never edit the generated core templates.

## Adopt

1. For a new project, copy the constitution template and complete the project section.
2. For an existing constitution, move only the principles unique to the project below the dividing
   line. Drop those the shared section already states, and show the maintainer any that conflict.
3. Bump the version recorded in the project section.

## Synchronize

Change a shared rule here first, then update every project. Preview before writing:

```powershell
./scripts/Sync-SpecKitProject.ps1 -Path ../example-app, ../example-api -Check
./scripts/Sync-SpecKitProject.ps1 -Path ../example-app, ../example-api -WhatIf
./scripts/Sync-SpecKitProject.ps1 -Path ../example-app, ../example-api
```

`-Check` exits with 1 on drift. The script validates every project before writing and never commits.
Without PowerShell, replace the shared section and copy the template by hand. To find every local
project, look for `.specify/memory/constitution.md` in the sibling repositories.

Run the check after `/speckit-constitution`, which rewrites the whole file, and after a Spec Kit
upgrade. Existing specifications are not rewritten; the length limit applies to new ones.
