# Container Setup and Deliberate Initialization

Read before choosing the installation owner, verifying tools or initializing generated files.

## 2. Prepare the Dev Container

Invoke the [Dev Container skill](../../containers-devcontainer/SKILL.md) in `add` or `reconcile` mode. It owns
image and Feature selection, lifecycle scripts, extension parity, lockfiles, Dependabot, and
build approval. Preserve the repository's application toolchain; do not replace it with a
Python-only image just to run Spec Kit.

Required capabilities:

* Python 3.11+ (or the selected release's higher minimum), `uv`, and Git.
* The `specify` executable installed once for the non-root development user, with its tool-bin
  directory on `PATH` in both terminals and the agent's execution environment.
* The chosen helper runtime: default to `--script sh` in a Linux container; use `ps` when the
  repository intentionally uses PowerShell and `py` when Python helpers are preferred. Include
  that runtime explicitly rather than inheriting the Windows host's default.
* Copilot available in the selected VS Code harness. Do not install an unrelated agent CLI or
  mount credentials just to satisfy a tool-presence check.

Use an exact published `specify-cli` version with `uv tool install`, or the official source-install
form pinned to a release tag. Verify availability before writing the pin. Let `uv` manage its
isolated tool environment; do not create a repository virtual environment or add Spec Kit to the
application's dependencies. Install through one image/Feature/lifecycle owner and never initialize
the repository from a container lifecycle hook.

The reusable [Specify installer](../scripts/Install-Specify.ps1) accepts an exact release version,
adds the non-root user's tool-bin directory to `PATH`, and verifies `specify version`. Compose it
with the generic Dev Container tool verifier from a thin repository lifecycle entry point only
when this repository needs Spec Kit; generic container initialization must not install it.

After an approved build or rebuild, run inside the container:

```text
python --version
uv --version
git --version
specify version
specify init --help
```

Confirm the reported CLI version matches the pin and the selected helper shell is available.
If rebuilding is declined or unavailable, report runtime validation as outstanding.

## 3. Initialize Deliberately

Run from the target repository root in the chosen environment. For a fresh, empty target, the
current Copilot/Linux setup is:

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
