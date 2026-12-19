# Portable Spec Kit setup

These are alternative installation owners, not consecutive steps. The examples use Specify
1.5.1 and Python 3.12. Verify the project pin and its `init --help` before adopting them.
The [helper choice](container-and-initialization.md#choose-a-helper-runtime) is independent
of both the editor host and the installer.

## Docker or Podman Dev Container

For a tooling-only profile with no application SDK requirements, this image provides Bash,
Git and an isolated package installer. It does not require a host engine socket in the container.

```json
{
  "name": "Spec Kit",
  "image": "mcr.microsoft.com/devcontainers/python:1-3.12-bookworm",
  "remoteUser": "vscode",
  "postCreateCommand": ["pipx", "install", "specify-cli==1.5.1"]
}
```

For an existing SDK image, reuse its installer. If it needs Python and the distribution
provides a supported version, add this entry under `features` **instead of** the creation
hook. Setting `toolsToInstall` replaces the Feature's default Python development tools.

```json
{
  "ghcr.io/devcontainers/features/python:1": {
    "version": "os-provided",
    "toolsToInstall": "specify-cli==1.5.1"
  }
}
```

Check `pipx list` and `specify version` as the development user. If pipx cannot create
its manual directory under a root-owned home subdirectory, set `PIPX_MAN_DIR` to a
writable directory under the user's data path.

Use an alternate profile when the normal environment requires unrelated
credentials or host mounts. On Windows, start the intended
[Podman machine](https://podman.io/docs/installation)
and verify the rootless connection first. With multiple profiles, pass the configuration
and engine explicitly to both startup and subsequent commands:

```bash
devcontainer up --workspace-folder . --config .devcontainer/spec-kit/devcontainer.json
```

Alternatively, for Podman:

```bash
devcontainer up --docker-path podman --workspace-folder . --config .devcontainer/spec-kit/devcontainer.json
devcontainer exec --docker-path podman --workspace-folder . --config .devcontainer/spec-kit/devcontainer.json specify integration status
```

Choose one command per clean environment. Do not reuse a container from the other engine.
Verify the engine actually selected, non-root workspace access and lifecycle output. A Docker
run does not demonstrate Podman compatibility. Avoid initializing into a bind mount as root:
private file modes can make the generated workflow registry unreadable to the editor user.
If a Podman Feature build fails to create apt temporary files, check `/tmp` permissions
in the preceding layer. If the default builder changed `1777` to `0755`, retry with
`--buildkit never` on the Dev Containers CLI. Verify the resulting mode and tool versions;
do not disable package signature checks.

## Native Linux or WSL

Open the project in the Linux environment. With Git, Bash and Linux `uv` available, run as
the development user. Obtain approval for tool downloads, including managed Python if missing.
Use a Linux filesystem for new work where practical; do not move an existing checkout silently.

```bash
uv tool install --python 3.12 'specify-cli==1.5.1'
export PATH="$(uv tool dir --bin):$PATH"
command -v specify
specify version
specify init --help
```

Ensure the editor inherits the same path. Check that WSL resolved Linux tools, not Windows
shims. No change to the distribution's system Python or the Windows host is necessary.

## Verify selection and discovery

On an initialized project, check `specify integration status` and `specify workflow list`.
For new projects follow [deliberate initialization](container-and-initialization.md#3-initialize-deliberately)
first. Verify actual skill discovery separately in a fresh editor session at the project root.

For the 1.5.1 Bash helpers, give each process a different existing feature directory:

```bash
SPECIFY_FEATURE_DIRECTORY=specs/001-example SPECIFY_FEATURE_NO_PERSIST=1 \
  bash .specify/scripts/bash/check-prerequisites.sh --json --require-tasks --include-tasks
```

Run concurrently against two populated fixtures and verify each returned directory and the
unchanged local pointer. `--paths-only` alone does not prove isolation: that mode already
suppresses pointer writes. An explicit directory without the no-persist guard can still change
the shared pointer. This protects selection, not simultaneous writes to the same files.
Check equivalent behaviour before switching releases or helper variants.
