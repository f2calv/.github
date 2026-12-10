---
name: containers-workflows
description: 'Run and maintain the centralized PowerShell container build and GitOps deploy scripts behind repository-root build and deploy shims. Use when building or deploying an image locally or changing those scripts; GitHub Actions CI belongs to github-actions-workflows.'
argument-hint: '[build|deploy] [repository=path] [options...]'
---

# Container Workflows

Before running bundled PowerShell scripts, follow the [runtime preflight](../skill-library/references/powershell-runtime.md).

Build container images and deploy application artifacts without copying orchestration logic between
repositories. Repository-root PowerShell and Bash files remain stable entry points and resolve the
implementations bundled here.

## Prerequisites

- PowerShell 7.6 or later
- Docker CLI and Buildx for cache-only builds, publication and deployment registry inspection;
  Podman supports explicit native-platform local builds with `-Load` or `-Run`
- Git and yq for deployments
- GitHub CLI and Helm for publication
- Pester 5.7.1 when changing this skill

Use [container tooling](../containers-tooling/SKILL.md) for Desktop/Podman setup and explicit
engine/provider/builder selection. Podman's Buildx alias does not satisfy the Docker backend's
full command/output contract.

## Quick Start

First follow [caller setup](./examples/caller-setup.md) for the shim templates, local configuration
and side-effect table. The following commands run from this skill's directory; supply the absolute
path of the application checkout:

```powershell
./scripts/Invoke-Build.ps1 -RepositoryRoot /src/example
./scripts/Invoke-Deploy.ps1 -RepositoryRoot /src/example -WhatIf
```

## Parameters Reference

Read the [parameter and side-effect contract](references/build-and-deploy-contract.md#parameters-reference) before invocation. Default builds are cache-only; `-Push` publishes, deployment is Debug-only and always pushes, and Podman supports explicit native local `-Load`/`-Run` only. Preserve digest-pinned GitOps changes and commit only the owned manifest.

## Workflow

1. Read the [caller setup](examples/caller-setup.md), resolve the explicit checkout and preserve
   unrelated changes. Confirm build versus deployment and the authorized side effects.
2. Select the verified engine and supported mode using the
   [parameter contract](references/build-and-deploy-contract.md#parameters-reference).
   Never start or switch engines implicitly.
3. Invoke the central script through the repository shim. Use deployment `-WhatIf` before an
   authorized write; a preview does not authorize publication, commit or push.
4. Report the resulting image identity, validation and any GitOps change separately from runtime
   acceptance. Follow the regression procedure below when the implementation changes.

## Script Reference

Repository shims resolve scripts from `~/.copilot/skills/containers-workflows/scripts` first, then
from a sibling `.github` checkout. Run all centralized regressions after changing either script:

```powershell
./scripts/Invoke-Tests.ps1
```

The root `build.sh` and `deploy.sh` files are compatibility launchers, not separate implementations.
They invoke the corresponding root PowerShell shim and therefore require `pwsh` on `PATH`. This
retires duplicated Bash deployment logic and keeps one Pester-covered implementation per workflow.

## Troubleshooting

Use the [symptom table](references/build-and-deploy-contract.md#troubleshooting) for shared-script discovery, missing dependencies, rejected manifests, registry access or builder resource pressure. Do not stop pre-existing workloads without authorization.
For registry response decoding and exact published platform coverage, use the
[OCI verification procedure](../dotnet-release-train/references/release-decisions-and-rollouts.md#oci-publication-verification);
successful parsing or an empty platform loop is not publication proof.

## Maintaining This Skill

- Parameters and behaviour of the central build and deploy scripts, kept in step with their tests.
- The repository-root shim contract whenever a consumer needs a new switch.
- The shared build-argument names every Dockerfile is expected to accept.
- Podman/Buildah argument-cache invalidation: remove the layer-cache restriction only after
  consecutive preview/clean version builds produce their exact requested runtime values.
- Keep caller templates and their argument/exit-code tests aligned with the implementations;
  document preview, publication and commit/push effects separately.
