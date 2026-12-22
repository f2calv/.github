# Reviewed planning checkpoints

This optional local [workflow](../templates/reviewed-sdd/workflow.yml) starts after specification
and any necessary clarification. It ends before implementation. Direct work needs no workflow.
Use the [delivery profiles](../../github-issues/references/issue-contract.md#choose-the-route)
and [checkpoint policy](../../../instructions/spec-kit.instructions.md). Keep the upstream workflow intact.

Use an initialized project, Spec Kit 1.5.1, Git with an up-to-date `origin/HEAD`, and Python
3.15 available as `python` for the [checkpoint helper](../templates/reviewed-sdd/checkpoint.py).
This does not change the project's Spec Kit helper language. Review the workflow and helper
together in a trusted location outside the target checkout. Confirm the integration CLI can
discover the shared skills and project commands. An editor session alone is not a CLI.

From the target root, select an exclusive feature branch, confirm `.specify/feature.json`
and any environment override match, and clear unrelated staging by agreement. Supply the
actual branch and feature. Invoking planning commands may use a paid integration; get approval
first. Do not use untrusted issue content as workflow inputs. In the executing shell verify
Git author and committer identity without printing them. For sibling central guidance set
`COPILOT_SKILLS_DIRS` and `COPILOT_CUSTOM_INSTRUCTIONS_DIRS` to the skills and instructions
directories respectively; verify with `copilot skill list` and `copilot instruction list`.

```text
specify workflow run <trusted-directory>/workflow.yml -i feature=specs/001-example -i branch=example-work -i profile=full
```

Use `lite` to omit the separate analysis pass only if optional. At each gate review the
changes, run the required privacy, formatting and commit-policy checks, explicitly stage
only reviewed Markdown and, at plan or tasks gates, reviewed `contracts/*.openapi.yaml`
files directly under the feature's contracts directory. Inspect the staged diff. Approval authorizes that local
commit and progression to the next listed step, not a push. Reject to stop. Never leave
another writer in the checkout. A clean, already tracked phase is a no-op.

Without a terminal, leave verdicts empty to pause. After explicit review and approval,
supply only the current gate's input on run or resume: `-i spec_verdict=approve`,
`-i plan_verdict=approve` or `-i tasks_verdict=approve`. Use `reject` to abort.
Never pre-authorize later gates or reuse a verdict for changed staging.

Planning and task generation run through the selected integration. Stop on unresolved
findings, unexpected agent commits or unsupported artifacts such as arbitrary YAML.
Use manual checkpoints for those cases. For a paused run, inspect `specify workflow status`
with the run ID, recheck branch, selection, index and permissions, then use
`specify workflow resume <run-id>`. Never resume a failed commit with changed staging
under an earlier approval. Re-review instead.

After task review, hand off implementation, code-linked progress commits and convergence
under separate authorization. Follow the [issue reconciliation checkpoints](../../github-issues/references/issue-contract.md#implementation-checkpoints)
after each validated phase commit and at convergence, including clearing verified blockers
and restoring regressed prerequisites. The planning workflow itself does not edit issues,
dispatch IssueOps, release or deploy.
