# Pre-commit Configuration and Execution

Apply the formatting contract, version checks, command recipes and diagnostics for
[pre-commit management](../SKILL.md).

## JSON Formatting

Prettier owns JSON layout fleet-wide, and the editor must use the same formatter or format-on-save
reverts the hook on every edit:

- The baseline `prettier` hook runs with `types_or: [json]` and reads indentation and line endings
  from `.editorconfig`. Exclude only tool-written files: dev container lockfiles, npm lockfiles,
  `.config/dotnet-tools.json`, and schemas written by a generator hook such as `helm-schema`.
- `end-of-file-fixer` and the top-level `exclude` carry no editor-churn exemptions for
  `appsettings*.json`, `launchSettings.json`, `.vscode/*.json` or `devcontainer.json`.
- Every repository's `.vscode/extensions.json` recommends `editorconfig.editorconfig` and
  `esbenp.prettier-vscode`. Never pin `[json]` or `[jsonc]` to `vscode.json-language-features`:
  it expands arrays that Prettier collapses.
- The Prettier extension also formats Markdown, which markdownlint owns. With a global
  `editor.formatOnSave`, set `"[markdown][instructions][prompt][skill][chatagent]":
  { "editor.formatOnSave": false }` in user settings; Copilot customization files use those
  language IDs, not `markdown`. Otherwise every edited file is rewritten wholesale and fails
  `MD004`/`MD007`.
- When accepting an edit or saving a file reformats it unexpectedly, look for working copies whose
  line endings differ from the index: `git ls-files --eol` lists them as `i/lf w/crlf`. Git hides
  the difference but EditorConfig rewrites the file on save. Delete and re-check-out those files
  when they have no uncommitted change, and format gitignored JSON such as `appsettings.Local*.json`
  with Prettier using `--ignore-path ''`, because the CLI skips ignored files while the editor does
  not.

## Current Shared Versions

Resolve latest versions live before changing these values. At the time this skill was last updated:

| Component | Version | Authority |
| --- | --- | --- |
| pre-commit runtime | `4.7.0` | PyPI `pre-commit` latest release |
| `pre-commit/pre-commit-hooks` | `v6.0.0` | GitHub latest release |
| `bmares/check-json5` | `v1.0.1` | GitLab latest stable tag |
| `rbubley/mirrors-prettier` | `v3.9.10` | GitHub latest tag, matching npm `prettier` latest |
| `igorshubovych/markdownlint-cli` | `v0.50.0` | GitHub latest release |

`pre-commit/mirrors-prettier` is archived; use the maintained `rbubley/mirrors-prettier` mirror.

The runtime pin must match the shared lint workflow and the bundled Docker fallback. Hook revisions
live in each repository configuration and are normally maintained by Dependabot.

## Required Workflow

### 1. Establish The Repository Set

1. Resolve explicit roots from the request or active workspace.
2. Verify each root with Git metadata.
3. Run the fleet audit:

   ```powershell
   pwsh ./.github/skills/tooling-pre-commit/scripts/Test-PreCommitFleet.ps1 `
     -RepositoryPath <repo1>,<repo2>
   ```

4. Classify missing files, CI drift, release-gate drift, Dependabot drift, version drift, and
   intentional local exceptions before editing.

### 2. Resolve Latest Versions

- Resolve the runtime from `https://pypi.org/pypi/pre-commit/json`.
- Resolve GitHub-hosted hooks from their latest release or stable tag.
- Resolve GitLab-hosted hooks from stable tags.
- Use `pre-commit autoupdate` only as evidence and review every resulting revision. It does not own
  runtime, CI, Dependabot, or Docker fallback versions.
- Reject prereleases unless the repository explicitly tests and requires one.

### 3. Align Repository Configuration

1. Add a missing root `.pre-commit-config.yaml` from the account baseline.
2. Merge rather than overwrite repository-specific exclusions and hooks.
3. Keep common hook revisions and arguments aligned across repositories.
4. Add or repair the Dependabot `pre-commit` ecosystem at `/`.
5. Add or repair the CI `lint` job and include it in release fan-in.
6. Remove automatic lifecycle-script updates; startup must never mutate tracked hook pins.

#### Generated Spec Kit Skills

When a repository retains upstream-generated Spec Kit skills unchanged, merge this exclusion into
its existing `markdownlint` hook rather than reformatting generated commands or disabling lint
repository-wide:

```yaml
- id: markdownlint
  exclude: ^\.github/skills/speckit-[^/]+/
  args: ["--disable", "MD013", "--disable", "MD034", "--"]
```

Keep the exclusion hook-local: other structural and whitespace hooks still apply, and authored
skills remain linted. Combine it with any existing hook exclusion rather than replacing that policy.
Verify matching generated paths and nonmatching maintained skills when changing the pattern.

### 4. Run Or Update Hooks

Use the bundled entry point from the central repository:

Keep the checkout stable while hooks run: finish edits first and coordinate concurrent agents.
Even non-mutating XML/YAML checks can report modified files when another writer changes source.
Inspect the exact fallout and rerun the unchanged full contract on stable source; never bypass a
failed hook. If a Docker hook repeatedly reports modification without a host diff, inspect the index
and, only during already authorized commit work, stage owned paths before that rerun.

When chaining validation with Git, invoke the runner in a child `pwsh`, use terminating PowerShell
errors and check `$LASTEXITCODE` explicitly. A script `exit` or nonterminating `Write-Error` must not
be mistaken for success by the enclosing command. A failed hook stops the caller before subsequent
staging, committing or pushing. For array-valued selections, retain the in-process binding recipe
below inside the child rather than passing a comma-joined path string.

```powershell
# Run every hook against every tracked file. Native pre-commit is preferred.
pwsh ./.github/skills/tooling-pre-commit/scripts/Invoke-PreCommit.ps1 `
  -RepoRoot <repository>

# Run one hook or selected files.
pwsh -Command '& ./.github/skills/tooling-pre-commit/scripts/Invoke-PreCommit.ps1 -RepoRoot "<repository>" -HookId markdownlint -Files @("README.md", "docs/example.md"); exit $LASTEXITCODE'

# Deliberately update hook revisions.
pwsh ./.github/skills/tooling-pre-commit/scripts/Invoke-PreCommit.ps1 `
  -RepoRoot <repository> -Mode Update

# Force the pinned Docker fallback even when native pre-commit is available.
pwsh ./.github/skills/tooling-pre-commit/scripts/Invoke-PreCommit.ps1 `
  -RepoRoot <repository> -ForceDocker

# Force the same fallback with Podman, without a global Docker alias.
pwsh ./.github/skills/tooling-pre-commit/scripts/Invoke-PreCommit.ps1 `
  -RepoRoot <repository> -ForceContainer -ContainerEngine Podman

# Explicit opt-in only; never invoke this automatically.
pwsh ./.github/skills/tooling-pre-commit/scripts/Invoke-PreCommit.ps1 `
  -RepoRoot <repository> -Mode InstallPrePush
```

Prefer normal `--all-files` execution (the runner default), then bounded `-Files` selections for
untracked/new files. Do not expand every tracked path into Windows argv: argument-limit failures
can misleadingly appear as output-encoding errors.

For nested paths on Windows, pass Git-style repository-relative filenames, as returned by
`git ls-files`, to `-Files`. Backslash-separated names can make hook type filtering skip existing
files. A `no files to check` result does not validate the requested files; correct the selection
and rerun.

The script prefers an existing `pre-commit` executable or installed Python module. When neither is
available it builds and launches `pre-commit-runner:4.7.0`, containing Python 3.15, Node 22, Git,
and pre-commit 4.7.0. A named cache volume preserves hook environments between runs.

Check `pre-commit --version` in the executing environment, including WSL. If its Python is
older than 3.11, use an approved isolated tool install such as
`uv tool install --python 3.15 pre-commit==4.7.0` rather than upgrading system Python.
For native execution, verify both the pinned pre-commit version and the configured hooks' runtime
requirements: `zizmor-pre-commit` v1.33.1 requires Python 3.11+, so Ubuntu 22.04's default Python 3.10
cannot prepare that hook; `markdownlint-cli` v0.50.1 requires Node 22+. Preflight both before preparing
hooks. Obtain approval before installing newer stable interpreters; use isolated environments rather
than changing system defaults. When changing Node, use a fresh session-local `PRE_COMMIT_HOME`:
cached `node_env-system` wrappers retain the old interpreter's absolute path.
`-ContainerEngine Podman` selects that engine if a fallback is needed; `-ForceContainer` bypasses
native execution. `-ForceDocker` retains its existing meaning and rejects a conflicting Podman
selection. Containers do not share image/cache stores across engines.

Bound both native-runtime discovery and engine/image-inspection probes with deadlines. An
unresponsive engine inspection blocks the fallback; it is not an executed hook failure. Repeated
retries never authorize restarting or pruning shared workstation resources.

If neither the engine nor a real Python executable is available, a reviewed, explicitly approved
portable toolchain may run the actual existing runner. Scope native Python, Node and Go cache/scratch
paths to ignored owned directories before hook preparation; Go caches can also exhaust disk.
Reclaim only inspected, owned completed-phase caches after their processes exit, retaining evidence,
never shared resources. Do not change global interpreters, defaults or registry settings, or install
Git hooks. A Store execution alias alone does not prove an executable runtime is available.

### 5. Verify

1. Parse every YAML configuration and workflow.
2. Run `Test-PreCommitFleet.ps1` again and require every repository to pass.
3. Run hooks against all files in every changed repository.
4. Review formatter changes and rerun once when needed.
5. Confirm the CI lint job and release dependency from the actual workflow structure.
6. Run the Pester suite after changing bundled scripts:

   ```powershell
   pwsh ./.github/skills/tooling-pre-commit/scripts/Invoke-Tests.ps1
   ```

7. Review diffs for lost local exclusions, vendored/generated churn, credentials, identifiers, and
   changes outside the explicit repository set.

## Troubleshooting

| Symptom | Resolution |
| --- | --- |
| `pre-commit` is unavailable | Use `Invoke-PreCommit.ps1`; it falls back to Docker automatically |
| Markdown hook reports an unsupported Node engine | Rebuild the bundled image; it includes Node 22 |
| Docker reports unsafe repository ownership | Use the bundled entrypoint, which configures `/src` as a safe directory |
| First Docker run is slow | Keep the named cache volume; hook environments are reused afterwards |
| Hook changes files and exits 1 | Review the diff, then rerun the same command once |
| CI `end-of-file-fixer` fails on files nobody edited by hand | Tool-written files such as generated `.slnx` solutions and exported SVG icons often lack a final newline; run the hooks on every new file before pushing |
| Every hook reports `no files to check` for `-Files a,b` | `pwsh ./script.ps1 -Files a,b` passes one comma-joined string; invoke the script in-process with `& ./script.ps1 -Files a,b` |
| A direct linter disagrees with CI | Run pre-commit from the repository root so config arguments and exclusions apply |
| `autoupdate` changes a justified frozen revision | Restore the intentional pin and document its constraint beside the revision |
| CI passes but release bypasses lint | Add `lint` to the release job's `needs` fan-in |
| PyPI download fails with TLS errors | Use the Docker fallback only if its image can build; otherwise report the network blocker |

## Reporting

Report:

- repositories audited and the source of scope;
- missing or repaired config, CI, release-gate, and Dependabot coverage;
- runtime and hook revisions before and after;
- repository-specific exclusions and hooks preserved;
- native or Docker execution mode;
- hook results and formatter-modified files;
- validation not run and why.

Keep public reports free of private repository names, paths, topology, identifiers, and credentials.
