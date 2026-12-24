---
name: github-runners
description: 'Add, check, update, troubleshoot and remove self-hosted GitHub Actions runners that serve one job and are then destroyed: ARM64 or x64 runners on Kubernetes with Actions Runner Controller, and Linux containers in Docker on Windows 11. Use when a job needs local hardware or a private network, when a self-hosted job stays queued, or when a runner must be upgraded or retired. Workflow authoring belongs to github-actions-workflows; container engine setup belongs to containers-tooling.'
---

# GitHub Runners

Run selected jobs on your own hardware without leaving a long-lived machine that any workflow can reach.
Use a GitHub-hosted runner unless the job needs local hardware, a private service or the saved minutes.

## Rules

- One job per runner, then destroy it. Never register a persistent runner.
- Never run fork pull requests, or any trigger an outsider can cause, on a self-hosted runner. Use only
  `workflow_dispatch`, `schedule` or a push to a protected branch.
- Prefer private repositories. In a public one a fork can edit the workflow file to request your label,
  so trigger rules alone do not protect it. The [repository baseline](../github-repository-baseline/SKILL.md)
  makes every external contributor wait for approval; apply it first, and never approve a fork run that
  uses the label.
- Never give a runner the Docker socket, a privileged container, a home directory, a source checkout
  or personal credentials.
- Select a runner by one label that names the hardware, such as `example-arm64`, never by `self-hosted`
  alone and never after one repository. A label routes a job; it does not authorize one.
- Register per repository on a personal account, which cannot share runners. An organization can share
  them through a runner group limited to selected repositories.
- Keep the credential that registers runners outside the runner itself.
- Ask separately before registering, deploying, updating or removing a runner, and before running a
  job on it. Previews and read-only checks need no approval.
- Keep real repository, cluster and host names out of public files.

## Choose a Profile

| Profile | Use for | Limits |
| --- | --- | --- |
| [Kubernetes with ARC](references/kubernetes-arc.md) | Always-available ARM64 or x64 capacity, scaling from zero | No container builds or service containers with the supplied template |
| [Docker on Windows 11](references/docker-windows.md) | Capacity you start by hand on a workstation, usually x64 | The same limits, only while the PC is awake, and the container can reach the local network |

Both run Linux jobs from the official runner image, without root access.

| Job | Result |
| --- | --- |
| Shell scripts | Proven on both profiles |
| Checkout, .NET build and code analysis | Proven on ARM64; not yet tried on Windows 11 |
| Other languages through a `setup-*` action | Not yet tried; check that the tool supports the architecture |
| Steps that need `sudo`, such as `apt install` | Does not work; use a derived image |
| Container image builds, `container:` jobs and service containers | Does not work; use a GitHub-hosted runner |
| Windows, macOS, iOS, Android builds and device tests | Not supported |

## Workflow

1. **Check what exists.** Look for a runner or scale set that already serves the repository, and who
   owns it: `gh api repos/<owner>/<repo>/actions/runners`, plus the GitOps repository for ARC.
2. **Check the job.** List its triggers, tools, architecture, secrets and network needs. Refuse it if a
   rule above fails, and say which one. For a public repository read the approval setting:
   `gh api repos/<owner>/<repo>/actions/permissions/fork-pr-contributor-approval` must return
   `all_external_contributors`.
3. **Preview.** Show the manifest diff or run the script with `-WhatIf`.
4. **Add** after approval, following the profile.
5. **Prove it** with a harmless `workflow_dispatch` job that prints `uname -m` and `id`. Confirm the
   runner disappears afterwards, then cancel a second run and confirm the same.
6. **Move the real job.** Set `runs-on` to the label, add `timeout-minutes`, and list the label under
   `self-hosted-runner.labels` in `.github/actionlint.yaml`.

## Update

- The runner image is pinned, so it does not update itself. GitHub stops assigning jobs to a version
  63 days after a newer one becomes available. Update monthly.
- Ask GitHub when the pinned version ends. After `runtime_deprecates_at` it receives no jobs, and they
  wait in the queue without an error; `null` means no date is set yet:
  `gh api repos/<owner>/<repo>/actions/runners/deprecations/<version>`.
- Compare the pin with the [latest runner release](https://github.com/actions/runner/releases), change
  it, then repeat the harmless job.

## Troubleshoot

| Symptom | Check |
| --- | --- |
| Job stays queued | The label matches exactly, the listener or script is running, and the runner limit is not reached. A job fails after 24 hours in the queue. |
| Runner starts but gets no job | The runner version is too old, or the repository differs from the registered one. |
| Job dies without an error | Out of memory. Compare the limit with the job's real peak. |
| Tool not found | The official image is minimal. Install the tool in the job or use a derived image. |
| Offline runner remains | Delete it by ID as shown in the profile. GitHub also removes an unused one after about a day. |

Never fix a stuck job by switching it to another machine without asking.

## Remove

1. Point the workflow back to a hosted runner and wait for running jobs to finish.
2. Remove the runner as described in the profile.
3. Revoke its registration credential if nothing else uses it.
4. Confirm that `gh api repos/<owner>/<repo>/actions/runners` no longer lists it, and report anything left.

## Maintaining This Skill

- Recheck the 63-day version window, just-in-time registration and the runner image's user and
  environment variables against GitHub's documentation.
- Recheck chart values and pod labels in the ARC template with each controller release.
- Record a profile as proven only after a real job, a cancellation and a removal have been observed.
