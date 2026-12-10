---
name: tooling-pre-commit
description: 'Audit, add, align, update, run and troubleshoot pre-commit: .pre-commit-config.yaml, hook revisions, runtime updates, CI lint gates, Dependabot, opt-in pre-push hooks and Docker or Podman fallbacks when native tooling is unavailable. Use when pre-commit hooks fail, drift or need updating.'
argument-hint: '[repositories=current-workspace|path,...] [mode={audit|align|update|run|install-pre-push|troubleshoot}] [files=...]'
compatibility: 'Native execution requires pre-commit 4.6.2 and Git. The container fallback requires a selected Docker or Podman engine with build/run support. Fleet auditing requires PowerShell 7.6 and Git.'
---

# Pre-commit Management

Before running bundled PowerShell scripts, follow the [runtime preflight](../skill-library/references/powershell-runtime.md).

Manage pre-commit as one repository-wide lint contract: root configuration, hook revisions,
Dependabot updates, local execution, and the required CI lint job. Prefer the repository's own
configuration and preserve justified exclusions rather than replacing every file with a generic
template.

## Scope And Safety

- Use [container tooling](../containers-tooling/SKILL.md) for engine setup and selection. Native
  pre-commit remains preferred; the fallback defaults to Docker and accepts explicit Podman selection.
- Resolve repositories from explicit paths or active workspace folders. Never enumerate a parent
  clone directory to infer scope.
- Treat every Git repository independently, including repositories in a multi-root workspace.
- Audit before editing. Record configuration, hooks, revisions, exclusions, CI, Dependabot, runtime
  pins, devcontainer tooling, and documentation.
- Preserve repository-specific `exclude`, hook arguments, local hooks, stages, language versions,
  and generated-file policy unless evidence shows they are stale.
- Never install a per-commit hook automatically. `install-pre-push` is an explicit user operation.
- Never run `pre-commit autoupdate` from a devcontainer lifecycle script or other automatic startup
  path. Dependabot owns routine hook updates; this skill handles deliberate fleet updates.
- Hooks may modify files. After every run, inspect `git status`, review the diff, and rerun the same
  command once when a formatter changed files.
- Follow repository visibility, privacy-scan, build/test approval, branch, commit, and push rules.

## Fleet Contract

Every repository must have:

1. `.pre-commit-config.yaml` at the repository root.
2. `default_install_hook_types: [pre-push]` so an explicit install creates the cheaper pre-push
   gate, never a per-commit gate.
3. A `.github/workflows/ci.yml` `lint` job that runs on pull requests and default-branch pushes.
4. Release fan-in that depends on `lint` when the repository creates releases.
5. A root Dependabot `pre-commit` ecosystem entry so hook revisions remain current.

Use the account-level [baseline configuration](https://github.com/f2calv/.github/blob/main/.pre-commit-config.yaml) as the nearest
shared precedent. Preserve local exclusions and hooks while aligning common hook sources and
arguments.

## Resource Loading

| When | Read |
| --- | --- |
| JSON/editor churn or formatter ownership | [JSON formatting](references/configuration-and-execution.md#json-formatting) |
| Comparing or updating versions | [Current shared versions](references/configuration-and-execution.md#current-shared-versions) and workflow step 2 |
| Auditing or aligning | [Detailed workflow](references/configuration-and-execution.md#required-workflow), steps 1–3, including generated Spec Kit exclusions |
| Running, updating or explicitly installing hooks | [Execution recipes and fallback behavior](references/configuration-and-execution.md#4-run-or-update-hooks) |
| Completing validation or diagnosing failure | [Verification](references/configuration-and-execution.md#5-verify), troubleshooting and reporting |

## Workflow

1. **Establish and audit the repository set.** Follow the audit command and classifications in
   step 1 before editing configuration, CI, runtime pins or local exceptions.
2. **Resolve versions live when changing them.** Use step 2 and the version table's authorities.
   Review intentional pins; hook autoupdate does not own runtime or fallback versions.
3. **Align the complete lint contract.** Follow step 3 and the JSON formatting section.
   Reconcile root config, Dependabot, CI/release fan-in and generated-file policy without replacing
   justified exclusions or introducing startup mutations.
4. **Run through the bundled entry point.** Load step 4 before invoking commands. Choose native
   or approved container execution and the correct file-selection form; fail before any Git
   publication if hooks fail or the requested files were skipped.
5. **Verify and report.** Complete step 5, inspect formatter fallout and use the reporting
   checklist. Distinguish repaired configuration from executed hooks and CI verification; report
   unrun validation and environment/network blockers.

## Maintaining This Skill

- Hook revisions and runtime versions in Current Shared Versions.
- Docker fallback behaviour, and troubleshooting entries for new hook failures.
