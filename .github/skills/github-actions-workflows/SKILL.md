---
name: github-actions-workflows
description: 'Create, align, audit and refactor GitHub Actions CI and deployment workflows using shared reusable workflows and composite actions, such as the public gha-workflows library. Use for a new repository''s ci.yml, adopting or changing a shared workflow, releasing a shared-workflow or Action change safely, required-check renames, and diagnosing startup failures, permission errors and skipped-but-passing checks.'
argument-hint: 'mode={create|align|audit|release} [archetype=library|app|action|terraform|minimal] [repository=path]'
---

# GitHub Actions Workflows

Build repository CI from the shared building blocks rather than inline steps, and change those
building blocks without breaking their callers. The always-on
[Actions instructions](../../instructions/github.actions.instructions.md) own the invariants: pinning,
permissions, naming, YAML style, security and release rules. This skill owns the workflow.

## Shared Building Blocks

Consult the [building-block catalog and its authoritative inputs](references/building-blocks.md) before writing inline jobs. Keep repository-specific checks local; repeated generic jobs are extraction candidates.

## Templates

Start a repository's `.github/workflows/ci.yml` from the matching template, then replace the
placeholders (`Example`, `charts/example`):

| Archetype | Template |
| --- | --- |
| NuGet library | [ci-nuget-library.yml](./templates/ci-nuget-library.yml) |
| Application with image and chart | [ci-app.yml](./templates/ci-app.yml) |
| GitHub Action | [ci-action.yml](./templates/ci-action.yml) |
| Terraform module | [ci-terraform-module.yml](./templates/ci-terraform-module.yml) |
| Documentation, GitOps or configuration | [ci-minimal.yml](./templates/ci-minimal.yml) |
| Browser-only npm application on Pages | [ci-frontend.yml](./templates/ci-frontend.yml) |

## Workflow

### 1. Inventory

1. List each workflow's jobs, `uses:` references and inline steps.
2. Run `actionlint` and `zizmor` (via the repository's pre-commit, or the `tooling-pre-commit` skill).
   When a caller has no local zizmor policy, pass the existing shared policy explicitly. Preserve
   its declared tag-pin convention without disabling the unpinned-uses audit.
3. Note the required status checks from the repository-baseline policy before renaming any job.

### 2. Compose The Caller

1. Pick the template and building blocks; delete inline jobs a building block replaces.
2. Grant each calling job the union of its callee's job permissions. GitHub validates every nested
   job's permissions at startup, including jobs an `if:` would skip.
3. Forward dispatch-only inputs only on `workflow_dispatch`:
   `${{ github.event_name == 'workflow_dispatch' && inputs.push-preview }}`.
4. Build dynamic JSON, such as `extra-repos`, in a `jq` step and pass it as an output.

### 3. Validate A Caller

For browser-only npm applications, forward the calculated build version and actual hosting base,
enable production browser tests in the build caller, and publish that tested artifact without
rebuilding. Tests must navigate relative to the configured base, including manifest/icons and
offline reload. Keep Pages on default-branch pushes only and require deployment success before
release tagging. See the frontend template; shared workflow additions need release before `@v1`
callers can use them.

1. `actionlint`, `zizmor` and the full pre-commit suite.
2. Pull-request CI. Without a pull request, dispatch `ci.yml` on the feature branch only when it has no
   side effects off the default branch; a workflow that pushes images or charts on dispatch does.
3. When a job now calls a reusable workflow, its check becomes `<job> / <callee job>`. Update the
   policy and apply it with the `github-repository-baseline` skill before merging, or the pull
   request blocks on a check that never reports.

### 4. Change A Shared Building Block

Follow the [shared workflow authoring reference](references/shared-workflow-authoring.md) for file
naming, packaging coordinates and release validation.

1. Keep the change backward-compatible for every caller found in an audit of all workspaces and
   owned repositories; record any removal as breaking in the pull request.
2. Extend the shared-workflows self-tests and fixtures to exercise the change.
3. An Action repository self-tests the Action from the commit under review with `uses: ./` against
   a fixture, with publication switched off. For a behaviour no fixture can reach, canary it: point a
   real caller at the branch ref on a temporary branch, dispatch it, then delete the branch. Prefer
   self-tests to a dedicated test repository.
4. A new composite action used by the workflows ships in two releases: publish the action, then
   switch the workflows to `@v1`.
5. Merge to release; the floating aliases move. Re-run one real caller against the released tag.

### Document Complex Workflows

Use the [workflow documentation procedure](references/workflow-documentation.md) when orchestration, artifact transfer or credential boundaries need a diagram. Trace actual execution and off switches; distinguish source-derived behavior from hosted evidence.

### 5. Report

List callers changed, check names renamed, validation evidence (job and test counts, not exit codes
alone), and anything deliberately deferred.

## Pitfalls

Use the [failure table](references/troubleshooting.md) to diagnose nested permissions, environment precedence, JSON construction, check-name drift, unsafe side effects and version-specific tooling failures.

## Maintaining This Skill

- The building-block table and templates when the selected shared library adds, renames or retires a workflow.
- Pitfalls observed while changing shared workflows; keep invariants in the instructions file.
- Workflow architecture pages when job dependencies, artifact formats, platform handling or
   side-effect and permission boundaries change.
- GitHub referenced-workflow SHA reporting and annotated-tag alias resolution.
- Validate templates with `actionlint` after every change.
