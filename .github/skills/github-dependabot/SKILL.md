---
name: github-dependabot
description: 'Audit, create, align and troubleshoot dependabot.yml by matching package ecosystems to manifests, lockfiles, workflows, containers, infrastructure and pre-commit hooks. Use for missing ecosystems or missing and noisy Dependabot pull requests.'
argument-hint: '[repositories=current-workspace|path,...] [mode={audit|align|troubleshoot}]'
---

# Dependabot Management

Keep `.github/dependabot.yml` aligned with the dependencies a repository actually owns. Derive
coverage from checked-in files, preserve justified repository-specific policy, and validate every
configured directory against an updateable manifest or dependency reference.

## Scope And Safety

- Limit fleet work to explicit repositories or the active workspace folders. Never enumerate a
  parent clone directory to infer scope.
- Treat each Git repository independently, including repositories nested in a multi-root workspace.
- Exclude generated, vendored, archived, fixture, build-output, and gitignored dependency trees
  unless the repository intentionally maintains them.
- Audit before editing. Report current coverage, missing coverage, stale entries, and policy drift.
- In `audit` mode, make no changes. In `align` mode, edit only the requested repositories after the
  inventory establishes the required ecosystems and directories.
- Preserve intentional `ignore`, `allow`, registry, grouping, label, assignee, and target-branch
  rules when their rationale still applies. Do not copy a local exception across the fleet.
- Never store secret values in `dependabot.yml`. Prefer automatic `GITHUB_TOKEN` access for
  GitHub-hosted packages, supported OIDC authentication, or Dependabot secrets for private
  registries.
- Do not run builds or tests without the approval required by the repository's workflow rules.
- Every package ecosystem the repository uses needs coverage, with one entry per manifest directory
  or a `directories` pattern covering them all. Automated updates pass through the same pull request
  checks as manually authored changes; never exempt Dependabot pull requests from required checks.

## Resource Loading

| When | Read |
| --- | --- |
| Inventorying manifests | [Ecosystem discovery](references/coverage-and-alignment.md#ecosystem-discovery) |
| Auditing or aligning | [Required workflow](references/coverage-and-alignment.md#required-workflow), including classification, policy and verification |
| Multiple roots or private sources | [Coverage and registry examples](examples/coverage-and-registries.md) and their selected templates |
| Missing, duplicate, noisy or failed updates | [Troubleshooting](references/coverage-and-alignment.md#troubleshooting) |
| Preparing the handoff or checking schema-sensitive options | [Reporting and official references](references/coverage-and-alignment.md#reporting) |

## Workflow

1. **Establish the repository set.** Confirm explicit/workspace Git roots and existing configuration
   using [step 1](references/coverage-and-alignment.md#1-establish-the-repository-set).
2. **Inventory dependency evidence.** Load the ecosystem table and
   [step 2](references/coverage-and-alignment.md#2-inventory-dependency-evidence). Inspect updateable
   references and independent resolution roots; an extension alone does not establish an updater.
3. **Produce the coverage matrix before editing.** Use
   [step 3](references/coverage-and-alignment.md#3-compare-configuration-to-evidence) to distinguish
   Missing/Partial coverage, stale or invalid entries, policy drift, intentional exceptions and
   unmerged updates. Configuration fixes do not merge existing Dependabot pull requests.
4. **Align only evidence-backed entries.** Follow
   [step 4](references/coverage-and-alignment.md#4-align-the-configuration) for the baseline,
   directory overlap, schedules, grouping, limits, target branches and registry rules. Merge the
   chosen example into the existing configuration rather than appending overlapping scenarios.
5. **Verify and report.** Complete
   [step 5](references/coverage-and-alignment.md#5-verify), then the reporting checklist.
   Prove coverage and directory matches locally; report registry/resolver uncertainty until
   GitHub's post-merge update logs establish acceptance and access.

## Maintaining This Skill

- Supported package ecosystems and their manifest and lockfile names.
- Grouping, schedule and ignore options as Dependabot changes them, and troubleshooting entries for
  new failure modes.
- Keep example coverage matrices, directory selections and registry references aligned with their
  templates; local parsing does not replace GitHub resolver/access verification.
