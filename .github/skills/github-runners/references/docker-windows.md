# Docker on Windows 11

Start a disposable Linux runner by hand on a workstation. The script requests a single-use registration
from GitHub, runs one container for one job and removes both.

## Limits

- The container can reach the local network and the PC through `host.docker.internal`. Container limits
  reduce risk but are not a boundary for hostile code, so run only jobs whose code you trust.
- Sleep, shutdown or a lost connection fails the running job. Nothing restarts it automatically.
- Container builds, service containers and Windows builds do not work here.

## Prerequisites

- Docker in Linux container mode; the [container tooling](../../containers-tooling/SKILL.md) skill
  covers installation and Podman.
- PowerShell 7.6; see the [runtime preflight](../../skill-library/references/powershell-runtime.md).
- `gh` signed in with administration access to the repository. The credential stays on the PC; the
  container receives only the single-use registration.

## Add

Preview, then start after approval:

```powershell
$Runner = @{
    Repository = 'example-owner/example-app'
    Label      = 'example-win11-x64'
    Image      = 'ghcr.io/actions/actions-runner:<version>'
}
./scripts/Start-DockerRunner.ps1 @Runner -WhatIf
./scripts/Start-DockerRunner.ps1 @Runner -JobCount 5
```

It waits for up to `-JobCount` jobs, one container after another, then stops. Defaults are 2 CPUs and
4 GB of memory. A public repository is refused unless you add `-AllowPublicRepository` and GitHub
requires approval for all external contributors.

Run the script on each PC that should offer capacity. PCs can share a label; use different labels when
their architecture differs.

## Check

```powershell
docker ps --filter label=github-runner
gh api repos/example-owner/example-app/actions/runners --jq '.runners[] | [.id, .name, .status, .busy]'
```

## Update

Change the `-Image` version. The script accepts only an exact version or digest, never `latest`.

## Remove

Press Ctrl+C. The script gives the runner up to 30 seconds to cancel its job, then removes the container
and the registration. If the PC lost power, GitHub fails the job after a while; delete a leftover
registration by ID:

```powershell
gh api --method DELETE repos/example-owner/example-app/actions/runners/<id>
```
