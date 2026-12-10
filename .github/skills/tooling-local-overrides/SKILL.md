---
name: tooling-local-overrides
description: 'Choose .gitignore, Git info/exclude or global excludes, and scope local-only Copilot instructions, skills and tool configuration. Use for environment-specific overrides, private guidance, ignore precedence and exclusion verification.'
---

# Local Environment Overrides

Separate what Git may publish, where an assistant should apply guidance, and what a tool
actually enforces. Choose each scope explicitly; none substitutes for the others.

## Prerequisites

Use an existing checkout, Git on PATH, and the user's stated target environment and paths.
Commands in the reference use PowerShell and the synthetic absolute repository path
`C:/work/example`; substitute the intended absolute path. No installation or host-policy change
is required. Follow the shared [workflow](../../instructions/workflow.instructions.md) and
[GitHub guidance](../../instructions/github.instructions.md) for permissions and publication.

## Choose the Boundary

| Need | Mechanism | Scope and limits |
| --- | --- | --- |
| Team-wide untracked build output or generated files | Tracked `.gitignore` | Travels with the repository; not conditional on host or environment. |
| Untracked files used only in this checkout | Git-resolved `info/exclude` | Local Git metadata, not committed; inspect linked-worktree sharing. |
| Personal editor or OS noise across repositories | `core.excludesFile` | Personal cross-repository scope; change only with explicit consent and preserve existing configuration. |
| Local-only assistant guidance | Private profile/workspace instruction or ignored skill | Guidance scope is separate from Git publication scope; verify client discovery. |
| Environment-specific runtime behavior | Explicit environment marker plus supported tool configuration/overlay | Check the consuming process, precedence and actual operation; prose does not configure tools. |
| Conditional Git configuration | Git `includeIf` | Conditions select Git configuration only, not shell environment or Copilot rules. |
| Mandatory restrictions | Deterministic tool checks, CI or tool policy | Enforce at the actual operation; guidance and ignore rules alone cannot enforce policy. |

Default to the narrowest requested scope. Do not change global configuration, host policies,
or a shared customization authority to solve a clone-local need.

## Resource Loading

| When | Read |
| --- | --- |
| Any ignore-rule choice | [Git ignore semantics](references/ignore-and-overlay-procedures.md#git-ignore-semantics) |
| Before editing and for final comparison | [State inspection commands and exit codes](references/ignore-and-overlay-procedures.md#inspect-without-changing-state) |
| Team-wide ignore alignment | [Alignment procedure](references/ignore-and-overlay-procedures.md#align-team-wide-ignore-rules) |
| Clone-local overlay | [Local-only procedure and probes](references/ignore-and-overlay-procedures.md#apply-a-local-only-override) |
| Private instructions or skills | [Assistant discovery, guards and tool enforcement](references/ignore-and-overlay-procedures.md#scope-assistant-guidance) |
| Final verification or rollback | [Acceptance and rollback](references/ignore-and-overlay-procedures.md#acceptance-and-rollback), then official references |

## Workflow

1. **Confirm the boundary.** Resolve the exact checkout, approved paths and permitted behavior.
   Choose from the boundary table rather than treating an ignore pattern as a security control.
2. **Inspect without changing state.** Load the reference's semantics and inspection sections.
   Capture status/staged baseline, tracking, resolved metadata and winning exclusions; distinguish
   command exit codes from tracking evidence and preserve existing configuration.
3. **Apply the selected procedure.** For team rules, use the alignment procedure and positive/
   negative probes. For clone-local work, follow the local-only sequence, excluding approved
   untracked paths before creating private content. Do not automatically untrack files.
4. **Verify guidance and behavior separately.** When assistant guidance is involved, load its
   scope/discovery section, inspect links to shared authorities and verify actual invocation.
   Configure and check the consuming tool independently; a prose guard does not enforce policy.
5. **Accept or roll back safely.** Complete every acceptance check against the original baseline
   and report sanitized evidence. Follow the rollback procedure without exposing private data,
   deleting pre-existing rules or discarding unapproved content.

## Maintaining This Skill

* Recheck Git precedence, negated-parent behavior, exit codes, default global excludes and
  `--git-path` resolution when supported Git versions or linked-worktree behavior change.
* Recheck VS Code discovery locations, ignored-file handling, Diagnostics, invocation and
  profile synchronization when the client or customization format changes.
* Recheck marker propagation, overlay precedence and enforcement at the actual consumer when
  shell, container, build or tool configuration behavior changes.
