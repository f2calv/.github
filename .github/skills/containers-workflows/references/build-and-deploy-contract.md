# Build and Deployment Contract

Read before forwarding parameters, selecting an engine or diagnosing the shared scripts.

## Parameters Reference

`Invoke-Build.ps1` builds every repository the same way, whatever its language. Each Dockerfile
accepts the shared `VERSION`, `CONFIGURATION`, `WORKLOAD`, `GIT_*` and `GITHUB_*` build arguments
and ignores any it does not declare.

| Option | Behavior |
| --- | --- |
| (none) | Validates the build for `linux/amd64,linux/arm64,linux/arm/v7` into the build cache only |
| `-Load` | Loads a single-platform image, the host platform by default, into the local image store |
| `-Run` | Loads the image as `-Load` does, then runs it interactively |
| `-Push` | Publishes the image to GHCR |
| `-Configuration` | Defaults to `Debug` when the repository has a `Dockerfile.Debug`, otherwise `Release` |
| `-Platforms` | Overrides the target platforms |
| `-WorkloadName` | Selects the assembly through the `WORKLOAD` build argument |
| `-Engine Podman` | Requires `-Load` or `-Run` on the native host platform; cache-only builds and `-Push` remain Docker/Buildx-only |

For example, `./build.ps1 -Engine Podman -Configuration Release -Load -Version 1.2.3` selects a
local Podman build without changing the Docker default. Select the Podman connection before
invocation; the script never starts or switches engines. Deployment still requires Docker/Buildx.

The Podman backend disables intermediate image-layer reuse (`--layers=false`): changed build
arguments can otherwise retain stale image environment values, as reproduced on Podman 5.8.10
and tracked in [the upstream Buildah cache issue](https://github.com/podman-container-tools/buildah/issues/5501).
This trades incremental-build speed for correct image identity; Docker/Buildx caching is unchanged.

A Debug build mirrors the sibling repositories named by `COPY deps/<name>` lines in
`Dockerfile.Debug` into `deps/`. The image is named `ghcr.io/<owner>/<repository>`, where the owner
is read from the repository's GitHub `origin` remote.

The build resolves a semantic version from an explicit `-Version` value or GitVersion and passes it
as the image's `VERSION` build argument. Mutable local tags such as `latest-dev` select an image but
never redefine the version.

`Invoke-Deploy.ps1` reads deployment-specific defaults from the caller's gitignored
`deploy.local.psd1`. Explicit command-line parameters take precedence.

Deployment builds are Debug-only. Both `-Configuration Debug` and `-Configuration:Debug` are
accepted; Release is rejected before side effects. Deployment always pushes, so a redundant `-Push`
is rejected too rather than binding as the build version and failing restore with NU1105. Normalize forwarded arguments in the invoking
deployment scope so a caller-bound `Rest` parameter cannot shadow the normalized value and bind
`Debug` accidentally as a positional build version. Cover this through the deployment entry point
and an actual build shim, not only by testing the normalization helper.

The deployment script reads each Argo CD manifest's `kind` and supports both `Application` and
`ApplicationSet`. It patches `.spec.source` for an `Application` and
`.spec.template.spec.source` for an `ApplicationSet`, failing on any other resource kind.

The pushed tag is mutable, so the script resolves its registry digest and writes the image tag as
`<tag>@sha256:<digest>` with `pullPolicy: IfNotPresent`. Every rollout is therefore traceable to
one image, and a pod reschedule cannot silently pick up a later push of the same tag.

The GitOps checkout may be shared with other sessions. The deployment commits only its own manifest
path, leaving anything else staged untouched, and stops without committing if the checkout switched
branch after the initial fast-forward.

Grafana dashboards ship inside the application chart as a `file://` subchart, so a `-Chart`
deployment publishes and rolls them out with the application. There is no separate dashboard
chart, manifest or deployment mode.

## Troubleshooting

| Symptom | Resolution |
| --- | --- |
| Shared script is missing | Link the central skills folder into `~/.copilot` or clone `.github` beside the caller |
| Debug dependency is missing | Clone it beside the caller or use a Release build |
| Manifest kind is rejected | Use an Argo CD `Application` or `ApplicationSet` |
| Registry authentication fails | Refresh GitHub CLI authentication with `write:packages` scope |
| Workstation is sluggish after a reboot | Docker restarts every idle per-repository builder the scripts created (`<image>1`). Stop them with `docker stop` on the `buildx_buildkit_*` containers; the scripts start them again when needed |
| GHCR owner cannot be derived | Add a GitHub `origin` remote; the image namespace is its owner |
| Laptop runs out of memory during builds | Run one scripted build at a time; each multi-platform build emulates arm under QEMU in its own builder |
