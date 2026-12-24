---
description: 'Spec Kit rules: short specifications, the centrally owned constitution section, and commit checkpoints for reviewed feature artifacts.'
applyTo: '**/specs/**/*.md, **/.specify/memory/constitution.md'
---

# Spec Kit

## Shared Governance

- Aim for about 500 words in a new `spec.md` and never exceed 1,000. State each rule once, and split a
  feature that needs more.
- Never edit a constitution between `## Shared Principles` and `Everything below is specific to this
  repository.` in a project. Change the central template, then synchronize every project through the
  `spec-kit-bootstrap` skill's
  [shared governance](../skills/spec-kit-bootstrap/references/shared-governance.md).

## Artifact Commits

For Spec Kit work, checkpoint reviewed Markdown on the feature branch before advancing.
If changes are pending, offer one local commit per group below and wait for the decision,
unless already authorized or auto-commit is enabled. Follow the [shared commit rules](workflow.instructions.md#commits-and-pushes).
If declined, leave the changes intact. A phase command alone never authorizes a commit or push.

- **Specify and clarify:** group the agreed specification and built-in quality checklist,
  not individual answers or interim drafts.
- **Plan:** group the plan, research, data model, contracts and quickstart. Reviewed
  `contracts/*.openapi.yaml` files may accompany Markdown here and in task corrections.
- **Checklist review:** group custom checklists with resulting refinements. Preserve reviewer
  decisions; committing a checklist does not signify approval.
- **Tasks and analyze:** group the task breakdown and consistency corrections before coding.
- **Implement:** commit task progress with the corresponding code and tests in the same
  repository. Keep cross-repository checkpoints separate. After each validated phase commit,
  follow the [issue reconciliation checkpoints](../skills/github-issues/references/issue-contract.md#implementation-checkpoints).
- **Converge:** reconcile all affected issues and commit any remaining corrections to behaviour and evidence.

Skip unchanged or omitted stages. If several stages already accumulated, offer one accurate
baseline rather than reconstructing history. Checkpoint a reviewed constitution change separately.
