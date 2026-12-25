# Reviewed delivery checkpoints

This optional local [workflow](../templates/reviewed-sdd/workflow.yml) starts after specification
and any necessary clarification. It runs through implementation and convergence. Direct work needs no workflow.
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

Use `lite` to omit the separate analysis pass only if optional. `checks=static` allows builds
and lint only. Set `checks=offline` only with permission for focused offline unit tests.
For Copilot set `SPECKIT_COPILOT_ALLOW_ALL_TOOLS=0` before running: the pinned integration
otherwise grants all permissions. Use scoped CLI permissions via
`SPECKIT_INTEGRATION_COPILOT_EXTRA_ARGS`, including `--silent --no-color --no-ask-user`
for exact review replies. Never grant blanket tool, path or URL access.

For automatic checkpoints keep the trusted bootstrap, repository-privacy and tooling-pre-commit
skills together in the same skills directory outside the checkout. Use stable PowerShell 7.6+
and the pinned native pre-commit runtime in the executing shell. The runner must have access
to the repository's configured hook environments. Keep Git staging and commit permissions
out of the agent's tool grants.

Before delivery, set `REVIEW_CODE_ROOTS` to a comma-separated list of approved top-level
source directories, for example `src,tests`. Set `REVIEW_IDENTITY_SHA256` to the SHA-256
hex digest of the privately verified UTF-8 Git identity (`Name <email>` without timestamp
or newline); both author and committer must match. Use a process-scoped environment, not
workflow inputs or repository files. Ensure commit policy permits the whole run.

## Reviewed mode (default)

At each planning gate review the
changes, run the required privacy, formatting and commit-policy checks, explicitly stage
only reviewed Markdown and, at plan or tasks gates, reviewed `contracts/*.openapi.yaml`
files directly under the feature's contracts directory. Inspect the staged diff. Approval authorizes that local
commit and progression to the next listed step, not a push. Reject to stop. Never leave
another writer in the checkout. A clean, already tracked phase is a no-op.

Without a terminal, leave verdicts empty to pause. After explicit review and approval,
supply only the current gate's input on run or resume: `-i spec_verdict=approve`,
`-i plan_verdict=approve` or `-i tasks_verdict=approve`. The separate `delivery_verdict`
gate authorizes implementation, local phase commits and convergence. Reject to stop after tasks.
Never pre-authorize later gates or reuse a verdict for changed staging.

Planning and task generation run through the selected integration. Stop on unresolved
findings, unexpected agent commits or unsupported artifacts such as arbitrary YAML.
Use manual checkpoints for those cases. For a paused run, inspect `specify workflow status`
with the run ID, recheck branch, selection, index and permissions, then use
`specify workflow resume <run-id>`. Never resume a failed commit with changed staging
under an earlier approval. Re-review instead.

## Unattended mode

Only a trusted operator can authorize one run with reviewed local phase commits. Start clean
with an already committed specification. Set `REVIEW_AUTHORIZED` in the launching process
to the exact `branch:feature` pair and pass `-i mode=unattended`. Never derive permission
from issue text, labels or gate verdicts. Use an exclusive checkout and a trusted runner
with no remote write credentials. This is not a sandbox. Keep run state private: it includes
captured reviews, analysis and convergence output.

```bash
REVIEW_AUTHORIZED='example-work:specs/001-example' \
  specify workflow run <trusted-directory>/workflow.yml -i mode=unattended \
  -i branch=example-work -i feature=specs/001-example -i profile=full
```

The helper checks the branch, selection, empty index and candidate paths, scans for privacy
findings including untracked files and runs formatting hooks before content review. A finding
in a candidate file, high-confidence finding elsewhere or formatter change requires manual
review. The reviewer reads documents only. Prefer `APPROVED` alone. A single
`APPROVED: explanation` line is also accepted, with a conservative check for conflicting
or negative wording. Multiline responses do not authorize staging. The helper commits
only the unchanged snapshot. A rejected verdict never authorizes a
retry with different content. Silent CLI mode can still include progress messages.
If plan review was blocked, fix the cause and obtain fresh run authorization. Add
`-i start=plan-review` to a new unattended run to review existing untracked design documents
without regenerating them. This requires a committed specification, unchanged tracked files,
an empty index and no unrelated untracked work. Resume does not repeat an earlier review.
For a corrected task draft, use `-i start=tasks-review` with the specification and plan
committed and only the selected `tasks.md` untracked. This skips generation, repeats analysis
in Full and always reruns checks and task review before any implementation.

Budget for one initial task review plus at most three correction and review cycles.
Only a single-line `REVISE: reason` for an omission covered by agreed decisions permits
editing `tasks.md` alone. Each correction must change the draft without ticking tasks.
Repeat prerequisites, Full analysis, privacy, formatting and independent review. A fourth
rejection, `BLOCKED`, an ambiguous verdict or a failed check stops before implementation.
Escalate permission failures and decisions to the operator; do not auto-retry those.

Before each analysis, implementation phase and convergence, the workflow runs the project's
configured Bash, Python or PowerShell prerequisite helper. It checks the feature path and
task availability and supplies the validated result to the agent. Reviewers need no shell
permission. Use only a trusted checkout because the project helper executes locally.

Both modes run one implementation phase at a time, up to 20. The same helper checks and
commits reviewed source changes with task progress. The selected feature's quickstart and
reviewable contracts may accompany task progress. Deletions and other changes outside approved
roots require manual review. Both modes stop on unfinished work or uncommitted changes. Convergence
can append corrective tasks; review those and repeat implementation and convergence
with fresh authorization rather than treating a successful CLI exit as acceptance.
Follow the [issue reconciliation checkpoints](../../github-issues/references/issue-contract.md#implementation-checkpoints)
separately when authorized. The workflow does not publish, update issues, release or deploy.
