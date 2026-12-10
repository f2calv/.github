---
name: github-repository-archive
description: 'Retire and archive GitHub repositories safely, including final documentation, open work, security, integrations and local cleanup. Use when a repository is being retired.'
argument-hint: 'repositories=owner/name,... [remove-local={true|false}]'
disable-model-invocation: true
compatibility: 'Requires git and an authenticated GitHub CLI account with repository administration permission.'
---

# Archive Repository

## Overview

Retire one or more GitHub repositories without losing unresolved work, misleading consumers, or
leaving active automation behind. Audit first, publish a final retirement notice through the normal
pull-request process, archive only repositories that pass the retirement gate, and remove local
clones only when the user explicitly requests it.

Archiving is not deletion and is not security remediation. GitHub preserves an archived repository
as read-only, including its issues, pull requests, releases, branches, comments, permissions, and
security findings. Unarchive the repository before making any later change.

## Prerequisites

- Resolve an explicit repository list. Do not infer a destructive fleet scope from a parent clone
  directory.
- Confirm the authenticated GitHub identity dynamically with `gh api user`.
- Confirm administrative access to every repository.
- Read repository-specific contribution, release, security, and workflow instructions.
- Obtain explicit user approval for:
  - archiving each remote repository;
  - closing or transferring human-authored work;
  - discarding uncommitted or unpushed local work;
  - deleting SonarQube projects, packages, releases, deployments, or local clones.
- Use the repository privacy workflow before publishing changes or comments from a public
  repository.

## Resource Loading

| When | Read |
| --- | --- |
| Beginning retirement | [Scope/state and open-work audit](references/retirement-runbook.md#1-establish-scope-and-state) |
| Assessing security and analysis | [Security audit and historical alerts](references/retirement-runbook.md#3-audit-security-and-analysis) |
| Publishing retirement documentation | [Notice template](references/retirement-runbook.md#4-publish-the-retirement-notice) and [final PR gates](references/retirement-runbook.md#5-create-and-merge-the-final-pull-request) |
| Archiving or explicitly cleaning local state | [Archive verification](references/retirement-runbook.md#6-archive-and-verify) and [optional cleanup](references/retirement-runbook.md#7-optional-local-cleanup) |
| Reporting partial or failed outcomes | [Reporting and troubleshooting](references/retirement-runbook.md#reporting) and [partial retirement handoff](examples/partial-retirement.md) |

## Workflow

1. **Audit the requested repositories and produce an exception report.** Follow the scope,
   open-work and security procedures before mutation. Verify exact identities, local state,
   automation, consumers and current-head security/analysis evidence.
2. **Resolve open work and external-consumer risks.** Use the runbook's author/disposition rules;
   automated authorship is not evidence that a security fix can be discarded.
3. **Add and merge a final retirement notice.** Preserve historical documentation and follow the
   notice and final-PR procedures, including current-head checks and remote default-branch read-back.
4. **Update repository metadata.** Apply the description and successor requirements from the notice
   procedure without inventing a replacement or exposing private details.
5. **Archive and verify each repository.** Complete every immediate pre-archive gate, send the
   authorized mutation and read back `archived: true` before claiming success.
6. **Optionally remove verified local clones and workspace entries.** Follow the separate local
   cleanup procedure only when requested. Finish with the runbook's per-repository reporting
   checklist, retaining uncertainty when post-mutation verification failed.

Do not combine these stages into one unchecked bulk mutation. A failure in one repository must not
hide or misreport the state of another.

## Stop Conditions

Stop the affected repository and report it when:

- identity or administrative access cannot be proven;
- human-authored work lacks a disposition;
- unpushed or unexpected local work exists;
- a critical or high current-head security finding remains;
- a required check or Quality Gate fails or is pending;
- a workflow or deployment is active;
- an external consumer would be broken without an agreed migration;
- the final retirement notice is absent from the default branch;
- archival or post-archive verification fails.

Continue processing independent repositories only when doing so cannot obscure the failure.

## Maintaining This Skill

- GitHub archive, ruleset and repository-settings behaviour, and the `gh` commands that inspect them.
- SonarQube project handling and the stop conditions used when a gate or API is unavailable.
- Keep reporting examples explicit about verification uncertainty, retained artifacts and separately
  authorized local cleanup; an accepted mutation is not a verified final state.
