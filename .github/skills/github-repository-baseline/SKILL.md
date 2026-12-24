---
name: github-repository-baseline
description: 'Audit, preview, apply, and verify consistent GitHub repository settings and default-branch rulesets. Use when standardizing repositories, migrating classic branch protection, checking baseline drift, creating a repository, or troubleshooting PlanGated and partial fleet runs.'
argument-hint: '[repositories=owner/name,... | all-owned] [mode={audit|whatif|apply|create}]'
---

# Repository Baseline

Before running bundled PowerShell scripts, follow the [runtime preflight](../skill-library/references/powershell-runtime.md).

Standardize GitHub repository settings through the policy and PowerShell tools bundled with this
skill. Use the scripts as the implementation authority and the linked runbook for operations.
The tools work for any GitHub account or organization; only the policy file is owner-specific.

## Prerequisites

- PowerShell 7.6 or later.
- GitHub CLI authenticated with repository administration access.
- Pester 5.7.1 only when changing the scripts or policy.
- A clean understanding of which repositories are in scope. Never infer private repository names for
  public output.

## Safety Model

- `Audit` is read-only and may run directly.
- `Apply -WhatIf` is read-only and must precede every real apply.
- `Apply` changes remote GitHub settings. Obtain explicit user approval for the requested scope.
- Pilot changes on a small representative set before a fleet-wide apply.
- Capture and compare the relevant remote state before and after a pilot.
- Never replace or delete unrelated custom rulesets. The reconciler migrates only canonical or named
  historical baseline rulesets.
- Never delete classic branch protection until the replacement ruleset has been fetched and verified.
- Treat `PlanGated` as an expected capability result, not as permission to bypass the unavailable
  protection.
- A policy's `publicRepository.requiredStatusChecks` are added to every public repository not listed
  in `sonarCloudGateExclusions`. Exclude a repository only while the check cannot yet report;
  private repositories never inherit these checks.
- Never persist credentials or include private repository identities in public issues, commits, logs,
  or examples.
- `actions.forkPullRequestApproval` decides whose fork pull requests wait for a maintainer before any
  workflow runs. Both bundled policies require `all_external_contributors`, because a fork can edit a
  workflow to request a self-hosted runner. It applies to public repositories only. It is a gate, not a
  block: approving a run executes the fork's code, so read its workflow changes first.
- `security.codeScanningDefaultSetup` turns on CodeQL default setup, which analyses every supported
  language, including GitHub Actions workflows, without a workflow file. GitHub rejects
  advanced-setup analyses once default setup is configured, so delete a repository's CodeQL workflow
  and merge that deletion before applying. Personally owned private repositories report `PlanGated`
  from fetched ownership metadata, without querying or mutating CodeQL setup. Private organization
  repositories require GitHub Code Security on an eligible Team or Enterprise plan; an unexplained
  HTTP 403 remains `Failed`, not proof of plan gating. See
  [GitHub security product availability](https://docs.github.com/en/get-started/learning-about-github/about-github-advanced-security).
  Omit the key to leave code scanning unmanaged.

## Resource Loading

| When | Read |
| --- | --- |
| Every reconciliation | [Policy selection and parameters](references/policy-and-runbook.md#policy-selection), then the [runbook](references/policy-and-runbook.md#runbook) |
| Composing an override or interpreting mixed outcomes | [Policy and partial-results example](examples/policy-and-results.md) |
| Changing policy or implementation | [Change procedure](references/policy-and-runbook.md#changing-the-policy-or-scripts) |
| Creating or resuming a repository | [New repository setup](references/policy-and-runbook.md#new-repository-setup) and [repository layout](references/repository-layout.md) |
| Failed, plan-gated or unexpected results | [Troubleshooting](references/policy-and-runbook.md#troubleshooting) |
| Understanding the bundled owner-specific policy | [Real-world example](references/policy-and-runbook.md#real-world-example-f2calv-policy) |

## Workflow

1. **Establish scope and policy.** Resolve one owner, explicit targets or approved `AllOwned`
   scope, and representative pilot shapes through the runbook. Select the policy using its
   documented precedence; do not broaden a named exception into fleet policy.
2. **Audit each setting.** Use the runbook's audit commands and status definitions. Investigate
   unexplained failures and existing advanced CodeQL paths before proposing default setup.
3. **Preview the exact intended change.** Follow the preview procedure, including state
   fingerprints for high-impact changes. Applying a policy reconciles all of its settings.
4. **Apply and verify the approved pilot.** Follow the pilot and verification checklists.
   Independently fetch rulesets, check migration/overrides/status checks, and prove idempotency.
   Diagnose and retry failed repositories individually.
5. **Expand only after the pilot passes.** Follow the fleet preview, approval, apply and
   authoritative audit sequence. Sample or enumerate exact post-state independently.
6. **Report verified results.** Use the runbook's reporting checklist and partial-results example.
   Distinguish setting counts from repository outcomes, capability gaps from enforced protection,
   and accepted mutation from verified remote state.

## Maintaining This Skill

- GitHub ruleset and repository-settings API fields, and newly required checks.
- Script parameters, and troubleshooting entries for new `PlanGated` or partial-run causes.
- Keep example overrides and result fields aligned with the reconciler; distinguish local report
  writes, remote reads, proposed mutations and verified post-state in every invocation example.
