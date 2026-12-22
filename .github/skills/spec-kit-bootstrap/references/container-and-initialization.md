# Container Setup and Deliberate Initialization

Read before choosing the installation owner, verifying tools or initializing generated files.

## 2. Prepare the Dev Container

Invoke the [Dev Container skill](../../containers-devcontainer/SKILL.md) in `add` or `reconcile` mode. It owns
image and Feature selection, lifecycle scripts, extension parity, lockfiles, Dependabot, and
build approval. Preserve the repository's application toolchain; do not replace it with a
Python-only image just to run Spec Kit.

Required capabilities:

* Python 3.11+ (or the selected release's higher minimum), `uv` or `pipx`, and Git.
* The `specify` executable installed once for the non-root development user, with its tool-bin
  directory on `PATH` in both terminals and the agent's execution environment.
* The [chosen helper runtime](#choose-a-helper-runtime) in the execution environment.
* Copilot available in the selected VS Code harness. Do not install an unrelated agent CLI or
  mount credentials just to satisfy a tool-presence check.

Use an exact published `specify-cli` version with `uv tool install` or
[preinstalled pipx](portable-setup.md#docker-or-podman-dev-container), or the official source-install
form pinned to a release tag. Verify availability before writing the pin. Let the installer manage its
isolated tool environment; do not create a repository virtual environment or add Spec Kit to the
application's dependencies. Install through one image/Feature/lifecycle owner and never initialize
the repository from a container lifecycle hook.

Without PowerShell, run `uv tool install "specify-cli==<version>"` with the verified pin
and expose the directory reported by `uv tool dir --bin` on `PATH`. Where PowerShell is
already available, the optional [Specify installer](../scripts/Install-Specify.ps1) handles
the pin, tool path and version check. Neither installer determines the generated script language.
Generic container initialization must not install Spec Kit.

### Choose a helper runtime

Use the pinned release's `specify init --help` as the authority for `--script`. These
are examples, not an allowlist. Check the actual interpreter inside the target environment.

| Example | Flag | Runtime check |
| --- | --- | --- |
| Bash | `--script sh` | `bash --version` (not just a POSIX shell) |
| Python | `--script py` | `python --version` or the interpreter named by the generated helpers |
| PowerShell | `--script ps` | `pwsh --version` |

Choose one variant for the shared generated files, not one per contributor. On Linux with
no project preference, Bash is a reasonable starting point if available. The CLI's isolated
Python runtime is not necessarily available to Python helpers on `PATH`. For a new variant,
confirm upstream support, document the runtime check and verify a representative generated
helper before claiming compatibility. Keep issue forms and workflow stages independent of it.

After an approved build or rebuild, check the chosen installer (`uv --version` or
`pipx --version`) and run inside the container:

```text
python --version
git --version
specify version
specify init --help
```

Confirm the reported CLI version matches the pin and the selected interpreter is available.
If rebuilding is declined or unavailable, report runtime validation as outstanding.

## 3. Initialize Deliberately

Run from the target repository root in the chosen environment. For a fresh, empty
target, this example selects Bash. Substitute the agreed `--script` value before initialization:

```text
specify init --here --integration copilot --script sh --non-interactive
```

For a non-empty repository, inspect potentially conflicting generated paths first, obtain explicit
approval for the merge, and only then add `--force`. That flag can replace managed files; it is not
a harmless non-interactive switch. Do not stash, commit, reset, or overwrite existing work
automatically. Stop for a preservation decision if customized generated files would be replaced.

Use `--ignore-agent-tools` only when the agent runs through the editor or elsewhere and the CLI's
executable check is inapplicable; it does not verify editor discovery. Do not add optional
extensions, presets, workflows, or the Git extension during basic bootstrap. Keep existing branch
naming and commit/push authorization unchanged.

Review the generated diff: expect `.specify/` and integration-specific skills or prompts, not
application rewrites. Preserve the central-instructions pointer and repository-specific guidance;
do not copy central skills into the target or let generated context replace existing instructions.
Keep Spec Kit's required artifact layout rather than moving its files into `docs/`.

### Workflow tracking

After initialization or upgrade, keep workflow definitions, `workflow-registry.json` and
reviewed feature artifacts in Git. Add `workflows/runs/` to `.specify/.gitignore` if missing.
Never ignore the whole workflows directory. Preserve local run snapshots, inputs, logs and
state for inspection and resume. If run files are already tracked, report them for review
rather than automatically untracking them.

Verify with `git check-ignore -v --no-index` that `.specify/workflows/runs/example/state.json`
is ignored but `.specify/workflows/speckit/workflow.yml` and the registry are not.
Check actual tracking separately with `git ls-files`.

TODO: Defer cross-job state transfer until IssueOps needs to resume a run on another runner.
Use explicit short-lived artifacts rather than Git commits. Review contents for sensitive
data and verify trusted provenance, repository, revision and workflow before restoring
run state, feature selection and any pending deliverables.
