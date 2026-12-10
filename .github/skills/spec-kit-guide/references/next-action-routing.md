# Choosing the Next Spec Kit Action

Consult after establishing the selected feature's evidence; it maps evidence to commands and optional alternatives.

## Choose The Next Action

Use the installed command skills as the authority for prerequisites and invocation syntax. The table
uses the central Copilot hyphenated names; adapt only when the current integration demonstrates a
different spelling. Read the relevant command definition before advising on version-specific behavior.
If a command is unavailable, say so rather than implying it is installed or silently installing it.

| Current evidence | Recommended next action | Alternative and tradeoff |
| --- | --- | --- |
| Spec Kit is not initialized | Use the Spec Kit bootstrap skill. | Explain the workflow first; setup needs a separate request. |
| Governance is missing or needs a deliberate change | `/speckit-constitution` | Reuse adequate existing governance; do not rewrite it for every feature. |
| No usable feature specification | `/speckit-specify` | Resume an existing explicitly selected feature instead of creating a duplicate. |
| Specification has consequential ambiguities | `/speckit-clarify` | Go to `/speckit-plan` only when those decisions are already resolved; skipping clarification leaves assumptions unchecked. |
| Specification is ready, no current plan | `/speckit-plan` | Skip a clarification pass when there are no unresolved material questions, not the planning prerequisites. |
| Plan is ready, task breakdown missing | `/speckit-tasks` | `/speckit-checklist` can audit requirements quality first; it does not create implementation tasks or prove runtime behavior. |
| Tasks exist, implementation not started | `/speckit-analyze`, then `/speckit-implement` after addressing blockers | Go directly to implementation if the consistency review is unnecessary and prerequisites hold; state the missed review. |
| Implementation or verification tasks remain | Resume `/speckit-implement` for actionable work. | Address an external/manual acceptance blocker first; repeating implementation cannot manufacture its evidence. |
| Implementation appears complete | `/speckit-converge` to compare the code against spec, plan and tasks. | Use `/speckit-analyze` for document consistency, not as proof that the implementation meets the specification. |
| Convergence added missing work | `/speckit-implement`, then reassess convergence. | Resolve changed requirements through the affected spec/plan/tasks before implementing obsolete work. |
| No remaining gaps and acceptance is evidenced | Follow the repository's review and delivery workflow. | There may be no next Spec Kit command; commit, PR and release are separate authorized actions. |

Offer at most two relevant alternatives, with the prerequisite and lost assurance for each skip.
`/speckit-checklist` is a requirements-quality aid, not a mandatory linear stage or runtime test suite.
Skip only optional reviews whose omission the workflow allows; never skip required artifacts,
unresolved blockers, constitution requirements, acceptance evidence or approval gates. Prefer a
concrete manual action over a command when that is what actually unblocks the feature.
