---
name: docs-adr
description: 'Create, refine, review and supersede architecture decision records (ADRs) and architecture design proposals. Use for evidence-backed decisions under docs/, local ADR drafts, GitHub issues labelled adr, alternatives and tradeoffs, source deep links, keeping a record current across sessions, and turning a design discussion into a decision record.'
---

# ADR Authoring

Produce a durable explanation of an architectural choice: what problem it solves, which alternatives
were considered, why the recommendation fits, and what would justify revisiting it. Default to a
local record; a design discussion is not authorization to implement, commit or publish it.

## Authorities and Boundaries

- Follow the [Markdown instructions](../../instructions/markdown.instructions.md) and
  [Mermaid instructions](../../instructions/markdown.mermaid.instructions.md). Draw current and
  proposed views with the [architecture diagrams skill](../docs-architecture-diagrams/SKILL.md);
  an ADR is where a target view lives until the code matches it.
- Use the [GitHub issues and pull requests skill](../github-issues-and-pull-requests/SKILL.md)
  for issue discovery, effective templates, metadata and remote verification.
- Apply the [repository privacy skill](../repository-privacy/SKILL.md) before public content.
  Related repositories can be evidence without being safe to identify in the published record.
- Use applicable domain skills for technical contracts. Do not copy their conventions into an ADR
  or make one session's technology choices mandatory for unrelated designs.

## Modes and Persistence

| Mode | Outcome |
| --- | --- |
| `draft` | Research and write a local proposed ADR or explicitly requested design document |
| `update` | Refine an existing proposal, integrating new requirements across affected sections |
| `review` | Report evidence, consistency, alternatives and validation gaps without editing |
| `supersede` | Write a separate record when the decision's subject changes, and link the two |
| `issue` | Prepare locally, then create/update an issue when that remote operation is authorized |

Use the repository's existing ADR path and numbering. Otherwise default to
`docs/adr-0001-<short-topic>.md`, choosing the next unused number. Do not relocate existing records
or invent a new documentation hierarchy merely to fit this skill.

Persistence choices are a local document, a GitHub issue with the exact `adr` label, or both:

- With no explicit remote request, persist under `docs/`. Do not create an issue automatically.
- For an issue-only request, prepare the draft locally in session storage, then publish the
  authorized issue; do not create a second tracked document unless requested.
- When both are requested, identify one canonical record. Prefer the document as the decision and
  the issue as the discussion/tracking entry, linking them instead of maintaining two independently
  edited full copies. If the issue is canonical, the document should point to it.
- Resolve genuinely ambiguous audience, ownership, canonical location or remote targets through
  one focused question. Do not re-ask choices the caller already supplied.

## Resource Loading

| When | Read |
| --- | --- |
| Researching a decision | [Scope and evidence](references/decision-record-workflow.md#1-establish-scope-and-evidence) and [deep-link policy](references/decision-record-workflow.md#2-deep-link-the-evidence) |
| Drafting or reviewing | [Decision content requirements](references/decision-record-workflow.md#3-write-the-decision-not-a-product-promise) and [ADR outline](assets/adr-template.md) |
| Refining or superseding | [Keeping the record current](references/decision-record-workflow.md#4-keep-the-record-current) |
| Explicit issue request | [Issue persistence procedure](references/decision-record-workflow.md#5-optionally-persist-as-a-github-issue) |
| Completing any mode | [Validation and reporting](references/decision-record-workflow.md#6-validate-and-report), then the official ADR reference |

## Workflow

1. **Establish scope and evidence.** Follow the research procedure before recommending a design.
   Preserve unrelated edits, examine existing decisions and distinguish wired implementation,
   published contracts, assumptions and unresolved facts.
2. **Deep-link material claims.** Apply the evidence table's location, revision and visibility
   policy. Verify defining symbols and remote availability rather than inventing resolving links.
3. **Write a decision, not a product promise.** Apply the outline and content requirements.
   Keep Proposed/Accepted status, implementation progress and observed acceptance evidence separate;
   compare credible alternatives and identify enforcing components and failure boundaries.
4. **Keep the canonical record current.** Use the update procedure for follow-up requirements,
   phase checklists and handovers. Supersede only when the subject changes rather than appending
   contradictory amendments.
5. **Publish an issue only when requested.** Follow the issue procedure for templates, metadata,
   the exact `adr` label, publication review and read-back verification. One canonical decision
   avoids independently maintained full copies.
6. **Validate and report.** Complete the validation checklist without implementing or deploying
   the proposal. Report location, status, canonical surface, evidence and blockers, distinguishing
   saved, committed and published.

## Maintaining This Skill

- Keep persistence/label steps aligned with the GitHub issue skill, effective templates and
  actual issue/label API behavior; do not duplicate that skill's command recipes.
- Recheck official ADR guidance, source permalink/anchor behavior and local template conventions
  when observed practice changes.
- Capture reusable lessons from later ADRs here or in the outline, while keeping domain-specific
  decisions and confidential examples out of the shared workflow.
