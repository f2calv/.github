# Shared Workflow Building Blocks

Consult when selecting a shared workflow or composite action before writing a caller.

## Real-World Example: Public Shared Workflows

Consult the selected shared library's catalogue, inputs and permission contracts before writing a
caller. For example, the public
[gha-workflows library](https://github.com/f2calv/gha-workflows#readme) provides the building blocks
below. Verify the corresponding published contract when using another library; prefer an existing
shared block to another inline copy:

| Need | Building block |
| --- | --- |
| Lint (pre-commit, actionlint, zizmor) | `lint.yml` |
| Version, tag and release | `gha-release-versioning.yml` |
| NuGet library build, test, pack and push | `gha-dotnet-nuget` composite action in a local `build` job; never a cross-repository reusable workflow, because nuget.org Trusted Publishing rejects it (see the NuGet instructions) |
| .NET, Go, Python, Rust or npm frontend build and tests | `app-build-dotnet.yml`, `app-build-go.yml`, `app-build-python.yml`, `app-build-rust.yml`, `app-build-npm.yml` |
| Static-site artifact preparation and trusted default-branch Pages deployment | `pages-publish.yml` |
| Container image, Helm chart, chart lint | `container-image-build.yml`, `helm-chart-package.yml`, `helm-lint.yml` |
| GitOps manifest bump | `gitops-helm-update.yml` |
| Terraform validate, test, plan, apply | `terraform.yml` |
| EF Core migration drift | `ef-migrations-drift.yml` |
| Action README major-tag check | `readme-ref-check.yml` |
| Public .NET SonarQube Cloud analysis | `sonarqube-dotnet.yml` (uses the companion Action's v3 contract; verify the wrapper's published reference) |
| Clone sibling repositories, read devcontainer tool versions | `clone-extra-repos` and `devcontainer-tool-versions` composite actions |

Keep a job inline only when it validates something specific to the repository, such as a chart
script test. Two inline copies of the same job are a candidate for a new building block.
