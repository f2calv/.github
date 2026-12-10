# Workflow Troubleshooting

Load for startup failures, missing checks, permission errors or skipped validation.

## Pitfalls

| Symptom | Cause and fix |
| --- | --- |
| `startup_failure`, no logs | Workflow-file error. Read the run page: usually a nested job requesting more permission than the caller grants |
| A completed job's logs are unavailable | Record the job's completed status separately; logs may remain unavailable until the containing workflow finishes. Wait for workflow completion before downloading evidence, and never infer log contents from status alone |
| A normalised value is ignored | A job or step `env:` of the same name overrides `GITHUB_ENV`; read raw inputs as `IN_*` |
| `format()` JSON is invalid | Literal braces need `{{ }}`; better, build JSON with `jq` |
| Pull request `BLOCKED`, all checks green | A required check name changed; update the ruleset policy |
| nuget.org push fails with `401` from the token exchange | The push runs inside a reusable workflow from another repository; nuget.org Trusted Publishing validates `job_workflow_ref`. Move the push into a local job |
| Dependabot pull request passes without testing | An actor-skipped job counts as passing; skip side effects, not validation |
| Self-test tags the shared-workflows repository | A nested release ran; pass `release: false` or guard by repository |
| Long-standing workaround such as `chart-testing-cli-command: skip` | Check the callee's history: the defect may already be fixed upstream |
| Pinned tool fails on a new language version | Bump the pinned tool, such as staticcheck for a new Go release |
| actionlint rejects a newly supported hosted-runner label | Verify a successful GitHub job used that exact label, then list only those verified labels in `.github/actionlint.yaml`; remove the workaround when actionlint recognises them |
