---
name: github-issues
description: 'Use when creating, updating or closing GitHub issues, triaging backlogs, validating issue forms, previewing migrations, organizing milestones and sub-issues, or assessing delivery readiness.'
argument-hint: 'mode={create|audit|triage|migrate|update|close} [repository=owner/name]'
---

# GitHub Issues

Resolve the repository, visibility and authenticated login dynamically. Apply `repository-privacy`
before publishing public content. The shared GitHub and workflow instructions govern permissions.

## Workflow

1. For backlog reviews start with the [compact audit and migration workflow](references/backlog-audit.md)
   before reading individual bodies. Follow the [PowerShell preflight](../skill-library/references/powershell-runtime.md)
   before running scripts.
2. Follow the [issue contract](references/issue-contract.md) for intake, triage, delivery
   route, readiness and completion. A submitted form does not authorize agent execution.
3. When work from an issue is finished, [reconcile its acceptance criteria](references/issue-contract.md#acceptance-criteria):
   tick what is proven, report what is missing, and ask about criteria that no longer fit.
4. Use the [templates](#templates) and verify the published result, not just the request.
   Report the URL, type, labels, assignee, changed relationships and remaining decisions.

## Templates

Keep generic YAML issue forms in the public account-level `.github` repository. A local
`ISSUE_TEMPLATE` configuration suppresses inherited templates; use it only for
repository-specific fields, not copies of central forms.

Creating an issue through `gh` or the API bypasses the web form. Resolve the effective form
first. Use its `title` prefix and write one `###` section per field `label`, in form order.
Omit optional fields only when empty. Answer submission checks truthfully and skip the
submission rather than tick a false one.

See the [submission guide](examples/completed-submissions.md), [bug draft](examples/bug-report.md)
and [task draft](examples/task.md) for synthetic examples with unchecked publication gates.

## Maintaining This Skill

Keep form inheritance, issue types, labels, pagination, review signals, guarded updates
and example headings aligned with the effective forms and tests.
