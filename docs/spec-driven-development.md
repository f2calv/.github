# Spec-Driven Development

How every repository goes from an idea to a reviewed change, with GitHub issues, Copilot,
[Spec Kit](https://github.github.io/spec-kit/) and, later, IssueOps. This page owns the method.
Each repository keeps only its own principles, specifications and results.

**Status:** direct Copilot work and manual Spec Kit are in use. IssueOps is
[proposed](https://github.com/f2calv/tutorizr/issues/58), not live.

## Who Reads What

| Artefact | Written for | Purpose |
| --- | --- | --- |
| Issue | People | The need, the boundaries and the acceptance criteria |
| `spec.md` | People | The behaviour to agree before building, in about 500 words and never more than 1,000 |
| `plan.md`, `tasks.md` and the rest | The agent | How to build it; open them when something looks wrong |
| Pull request | People | What changed and the evidence for it |

A decision that needs a person belongs in the issue or the specification, never only in a plan.

## Choose a Route

Use the least process the change needs. Installing Spec Kit does not make it mandatory. The
[issue contract](../.github/skills/github-issues/references/issue-contract.md#choose-the-route)
defines the direct, SDD Lite and SDD Full profiles.

```mermaid
flowchart TD
    classDef terminal fill:#dcfce7,stroke:#15803d,color:#14532d
    classDef owned fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a
    classDef person fill:#ede9fe,stroke:#6d28d9,color:#2e1065
    start([Report or idea]):::terminal --> route
    subgraph triage [Maintainer]
        route{"What needs deciding?"}:::person
        route -->|Uncertain value| research[Compare options]:::owned
        research --> decision([Record recommendation]):::terminal
        route -->|Small understood fix| direct[Use Copilot and shared skills]:::owned
    end
    subgraph design [Contributor with Spec Kit]
        route -->|Substantial change| specify[Specify observable behaviour]:::owned
        specify --> plan[Review the plan and tasks]:::owned
    end
    direct --> build
    plan --> build
    subgraph delivery [Contributor and reviewer]
        build[Implement and validate a phase]:::owned --> verify[Commit and reconcile affected criteria]:::owned
        verify -->|More phases| build
        verify -->|Final reconciliation| review{"Checks and review passed?"}:::person
        review -->|Changes needed| build
        review -->|Yes| merge[Merge after approval]:::owned
    end
    merge --> done([Record acceptance and close]):::terminal
```

| Example | Route | Evidence to show |
| --- | --- | --- |
| [Button contrast](https://github.com/f2calv/tutorizr/issues/55) | Direct fix: a localized colour change | [Contrast measured before and after](https://github.com/f2calv/tutorizr/blob/main/specs/001-button-contrast/verification.md); a build alone does not prove readability |
| [Pause and resume](https://github.com/f2calv/tutorizr/issues/56) | Specify first: what happens to a partial answer or a dropped call? | Agreed scenarios linked to the pull request and observed behaviour |
| [Tutor organization](https://github.com/f2calv/tutorizr/issues/51) | Investigate first | Options compared, including no change, and a recorded decision |

## Run Spec Kit

These are Copilot chat commands, not shell commands. Review and commit each result before the next step.

| Step | Command | Review |
| --- | --- | --- |
| Specify | `/speckit-specify`, then `/speckit-clarify` if anything is undecided | The specification |
| Plan | `/speckit-plan` | Only decisions raised for you |
| Break down | `/speckit-tasks`, then `/speckit-analyze` for larger work | Blockers it reports |
| Build | `/speckit-implement`, then `/speckit-converge` | The pull request |

- [Session tutor](../.github/skills/spec-kit-guide/SKILL.md): where you are and what to do next.
- [Bootstrap](../.github/skills/spec-kit-bootstrap/SKILL.md): set up a repository in WSL or a Dev Container.
- [Reviewed checkpoints](../.github/skills/spec-kit-bootstrap/references/checkpoints.md): run planning
  from the command line, pausing at each review.

## Finish the Issue

Compare each acceptance criterion with real evidence. Tick what is proven, say what is missing, and ask
before refining or dropping a criterion that no longer fits. The
[acceptance criteria rules](../.github/skills/github-issues/references/issue-contract.md#acceptance-criteria)
apply to every route, including a direct fix. Use `Refs #123` rather than a closing keyword while
acceptance is pending.

## Keep Repositories Consistent

Every Spec Kit repository has the same shared principles in its constitution, followed by its own, and
the same short specification template. Change the shared part here, then synchronize; see
[shared governance](../.github/skills/spec-kit-bootstrap/references/shared-governance.md).

## IssueOps

In the proposed pilot, a label on an issue requests one action. For example, `agent:specify` stops at a
draft for review, not a code change.

```mermaid
flowchart TD
    classDef terminal fill:#dcfce7,stroke:#15803d,color:#14532d
    classDef owned fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a
    classDef failure fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d
    start([Maintainer requests one action]):::terminal --> admit
    subgraph control [IssueOps]
        admit{"Actor, scope and revision approved?"}:::owned
        admit -->|No| hold([Stop and explain why]):::failure
        admit -->|Yes| claim{"Can this run claim the issue?"}:::owned
        claim -->|Already claimed| existing([Link the active run]):::terminal
        claim -->|Yes| dispatch[Select an eligible environment]:::owned
    end
    subgraph execution [Isolated agent session]
        dispatch --> work[Run only the approved step]:::owned
        work --> result{"Reviewable result within limits?"}:::owned
        result -->|No| stop([Report blocker or failure]):::failure
        result -->|Yes| handoff([Link evidence for human review]):::terminal
    end
```

If no suitable runner is available, the run reports a blocker instead of moving to another machine.
Changed scope, cancellation or an exhausted limit stops it, and a retry needs a new decision. A
successful run neither closes the issue nor merges the pull request. A public issue is input, not
permission to run code. The [runner skill](../.github/skills/github-runners/SKILL.md) covers where jobs may run.

### Issue Type Selects a Starting Point

| Form | Native GitHub type | Suggested route and result |
| --- | --- | --- |
| Bug | Bug | Direct fix for a known cause; otherwise consider the optional [bug workflow](https://github.github.io/spec-kit/guides/bugfix.html) to assess, fix and test against the report. |
| Feature | Feature | [Specify, plan and break down the work](https://github.github.io/spec-kit/quickstart.html) into `spec.md`, `plan.md` and `tasks.md`. |
| Task | Task | Use direct Copilot for a bounded change or the feature workflow for substantial engineering work. One GitHub Task is not one line in `tasks.md`. |
| Spike | Task | Research manually or use the optional [idea assessment workflow](https://github.github.io/spec-kit/guides/assessment.html). End with a decision, not implementation. |
| Epic | Feature | Organize child issues. Choose the route per child rather than generating one specification for the whole epic. |
| Support | No required type | Answer the question or link a separate actionable issue. No Spec Kit step. |

### State Describes Progress

The `status:` and `agent:` labels are proposed and not installed. Use at most one status and one
pending action.

| GitHub state | Proposed status label | What a reviewer should expect |
| --- | --- | --- |
| Open | `status:needs-triage` | Confirm the problem and choose a route. No Spec Kit artefact required. |
| Open | `status:needs-input` | A decision is missing. Clarify the issue or use `/speckit-clarify` on an existing specification. |
| Open | `status:ready` | Scope and evidence are agreed for the next step. Nothing starts automatically. |
| Open | `status:in-progress` | One owner is working on the approved step, not necessarily writing code. |
| Open | `status:blocked` | A prerequisite is unavailable. Record what would unblock progress. |
| Open | `status:failed` | The run stopped unsuccessfully. Link the failure and last usable result. |
| Open | `status:in-review` | Review the specification, findings, plan or PR against the requested outcome. |
| Closed | None | Record completion evidence or why work was not planned. Neither is a Spec Kit command. |

### Action Requests Select One Step

| Proposed request | Spec Kit equivalent when applicable | Stop for review at |
| --- | --- | --- |
| `agent:research` | Optional assessment or bounded research; no universal command | Evidence, limitations and recommendation |
| `agent:specify` | `/speckit-specify` | Draft specification and open questions |
| `agent:plan` | `/speckit-plan`, then `/speckit-tasks` only after plan review and approval | Plan first, then independently verifiable tasks |
| `agent:implement` | `/speckit-implement` for approved tasks, or direct Copilot for an approved small fix | Changes and authorized verification evidence for PR review |

## Supported Environments

Contributors do not need Spec Kit tooling on native Windows. Specify 1.5.1 with Bash helpers was checked
in three Linux environments on a Windows host:

| Environment | What was observed |
| --- | --- |
| Docker Dev Container | Dev Containers CLI 0.92.0 built the tooling with Python 3.12.3 |
| Podman Dev Container | Rootless Podman 5.8.10 built it with `--buildkit never`; the default build left `/tmp` unwritable |
| Native WSL | Ubuntu with isolated `uv` 0.9.18 and Python 3.12.12, leaving the system Python alone |

Current setup pins Python 3.15, which is newer than those checks. They do not cover native Windows,
macOS or an unattended agent run.

Two sessions can work on different features at once. Set both variables in each session:

```bash
SPECIFY_FEATURE_DIRECTORY=specs/001-example SPECIFY_FEATURE_NO_PERSIST=1 \
  bash .specify/scripts/bash/check-prerequisites.sh --json --require-tasks --include-tasks
```

The directory alone can change the shared selection. This does not protect files from simultaneous edits.
