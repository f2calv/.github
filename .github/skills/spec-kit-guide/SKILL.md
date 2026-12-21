---
name: spec-kit-guide
description: 'Read-only Spec Kit session tutor. Use when asking where am I in the process, what ran last, what comes next, how to resume after context switching, or which Spec Kit stages can be skipped. Distinguishes observed command outcomes from saved feature state and explains alternative next commands and their prerequisites.'
argument-hint: '[feature=path] [question=where-am-I|next|alternatives]'
---

# Spec Kit Session Tutor

Orient the user in the current Spec Kit workflow, explain the next useful action and offer safe
shortcuts. Keep the answer short and specific to the selected feature, not a generic command tour.
Invoke `/spec-kit-guide`, optionally naming a feature or asking which stages can be skipped.

## Establish Where You Are

1. Identify the active repository and any feature explicitly named in this conversation or request.
   Compare it with the effective `SPECIFY_FEATURE_DIRECTORY` environment override and the project's
   `.specify/feature.json`, when present. Read the installed routing rules if needed; versions differ.
   A shared persisted selection may have changed in another session. If evidence conflicts or multiple
   features are plausible, show the candidates and ask one focused question. Never silently switch
   features, use the newest folder, or assume the Git branch identifies the feature.
2. Find the last actual Spec Kit invocation and its outcome visible in this conversation, including
   failures, partial runs and interruptions. A suggested command is not an invocation. If history is
   missing after a context switch, say "Last command: not observable in this session." Do not invent
   history from timestamps, Git commits or artifact existence. Do not search other sessions unless asked.
3. Read only the selected feature's nearby evidence: `spec.md`, `plan.md`, `tasks.md`, relevant
   checklists and recorded verification or handover notes. Inspect the constitution when it affects
   readiness. Summarize missing/stale artifacts, unchecked tasks and actual blockers. A file's presence
   does not prove a command succeeded; checked tasks do not prove acceptance or tests passed.
4. Distinguish the last observed command from the current inferred stage. Other sessions can update
   shared files; this is a snapshot, not an exclusive session ledger. Surface conflicting or stale
   evidence rather than reconciling it by editing files.

## Choose The Next Action

Use the [delivery profiles](../github-issues-and-pull-requests/references/issue-contract.md#choose-the-route)
even outside IssueOps. Spec Kit coordinates the work; it does not replace shared engineering skills.
Before recommending a phase, check the [reviewed checkpoint](../../instructions/spec-kit.instructions.md)
for the preceding phase. Group routine next actions within granted permissions, not unresolved decisions.

During acceptance, distinguish a failed requirement from a new idea. Fix blockers, but route
independent improvements to the backlog instead of silently expanding the feature. Record
passes, failures, waivers and transfers separately, including evidence limitations and who
accepted them. Agree which platforms are release targets and which are debugging aids.
Where local references permit, validate development builds before publishing dependencies.
Check resolved references again for release; development success does not prove package availability.

Use the [evidence-to-action table](references/next-action-routing.md), adapting syntax only to the installed command definitions. Offer at most two alternatives with prerequisites and lost assurance. Skip only optional reviews, never required artifacts, blockers, acceptance evidence or approval gates; a manual action may be the true next step.

## Progress Flow

Include one small fenced `flowchart LR` and a plain-text current/next fallback using the [progress-flow example and marker rules](examples/progress-flow.md). Mark NOW/NEXT only from evidence; arrows never grant execution permission.

## Response Shape And Boundaries

Return the selected repository/feature, the last observed command with outcome (or unknown), the
current stage with one or two evidence links, one recommended next action with its purpose, and up to
two useful alternatives. Mention the first blocker or approval needed. For example, an installed
extension with editor invocation unverified needs that editor check before final acceptance, not
another implementation pass. Do not report the feature complete merely because most tasks are checked.

Explain only. Do not invoke suggested commands or their hooks, run setup scripts that persist state,
edit tracking files, execute tests, install tools, commit or push. A request to tutor or list shortcuts
does not authorize those actions. Leave execution to a separate explicit request and the owning
command's instructions. Do not create a second progress ledger or require a new tracking document.

## Maintaining This Skill

- Recheck command availability, invocation names and prerequisites when the installed Spec Kit or Copilot integration changes.
- Recheck feature-routing precedence and read-only inspection when Spec Kit changes its selection files or environment overrides.
- Keep command outcomes distinct from artifact inference, especially after context compaction or concurrent-session edits.
- Recheck Mermaid rendering conventions when the chat client changes; retain explicit text markers and the plain-text fallback.
