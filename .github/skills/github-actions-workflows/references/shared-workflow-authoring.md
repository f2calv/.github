# Shared Workflow Authoring

Rules for changing the shared-workflows repository or an Action repository, beyond the always-on
[GitHub Actions instructions](../../../instructions/github.actions.instructions.md).

## File Naming

- A shared (cross-repository) workflow has a non-underscore filename with an `_`-prefixed `name:`,
  for example the file `app-build.yml` declaring `name: _app-build`.
- A local reusable workflow has an underscore-prefixed filename, such as `_publish-artifacts.yml`,
  distinguishing it from top-level entry-point workflows.

## Helm Packaging Coordinates

For the shared Helm packaging workflow, pass the full final OCI coordinate as `chart-repository`,
such as `${{ github.repository_owner }}/charts/example`. The workflow pushes to
`dirname(chart-repository)` and derives the package name from the `chart-path` directory basename,
so that basename, `Chart.yaml` `name` and the coordinate's final segment must match. Never insert
the source repository name into the artifact path; that produces nested coordinates such as
`<owner>/<source-repository>/<chart-name>`.

## Public SonarQube Cloud Analysis

- Retain automatic analysis where eligible; never enable automatic and CI-based analysis for the
  same project. Use a shared CI scanner when compiled source, coverage or unsupported automatic
  analysis requires it.
- Reuse the existing `gha-sonarqube-dotnet` Action for .NET scanner logic. The
  `sonarqube-dotnet.yml` wrapper uses that Action's v3 contract; publish the Action first,
  then the wrapper, then migrate callers. Verify published references before adoption.
- Prefer the official `SonarSource/sonarqube-auth-action@v1` for secretless public Cloud scans.
  Enable secretless analysis in the bound SonarQube Cloud organization, grant only the analysis job
  `contents: read` and `id-token: write`, and restore workloads before requesting its 30-minute
  token. Pass discovered project/organization keys rather than hardcoding owner coordinates.
- Analyze the repository root and supported fixture/test sources; exclude generated output, not
  all tests. C# needs a compiled project and all relevant platform targets. Keep normal build,
  language lint and smoke-test gates; a Sonar scan does not replace them.
- Fail authentication, scanner, build and Quality Gate errors explicitly; never treat an absent
  token or skipped scan as success. Verify fork and Dependabot OIDC behavior in hosted CI before
  requiring the check. Never run untrusted PR source with `pull_request_target`.
- Include the analysis job in release fan-in. Keep temporary baseline exclusions until the expected
  `SonarCloud Code Analysis` check reports, then remove and apply them through the baseline skill.
- The first main-branch Cloud analysis establishes the baseline and may return an uncomputed
  Quality Gate, causing a waiting scanner to fail. Rerun analysis on the unchanged commit; Cloud
  computes the gate after the second analysis. If it remains uncomputed, verify the project's new
  code definition rather than disabling the gate.

See the [official secretless setup](https://docs.sonarsource.com/sonarqube-cloud/analyzing-source-code/ci-based-analysis/github-actions-for-sonarcloud/secretless-github)
for organization prerequisites and the underlying ephemeral-token contract.

## Release Validation

Action and reusable-workflow repositories validate before release that their README consumer
examples reference the exact floating major tag computed by GitVersion, such as `owner/action@v2`
or `owner/workflows/.github/workflows/build.yml@v1`; `@v2.1` must not satisfy an `@v2` check.
Include that validation job in the release job's `needs`, and pass its validated
`major.minor.patch` values to the release step rather than a `FullSemVer` value that may contain
build metadata.

## Verify Released References

- Refresh a local moving Action alias with a scoped forced refspec, for example
    `git -C <repository> fetch origin +refs/tags/v1:refs/tags/v1`. Do not force-fetch immutable tags.
- GitHub's `referenced_workflows.sha` can identify an annotated tag object rather than its commit.
    Peel the tag with `git rev-parse 'v1^{commit}'`, or follow the API tag object, before comparing
    the caller's resolved reference with the released commit.
- Verify the caller's current-head CI against that released reference; a prior feature-ref run
    does not validate the published alias.
