# Container Tool Troubleshooting

Trace the selected host/toolchain before changing tracked application configuration.

| Symptom | Evidence and response |
| --- | --- |
| CLI exists but engine is unreachable | Check the selected machine/context, endpoint and service state; do not automatically launch Desktop |
| A command reaches the wrong engine | Inspect process-local Docker environment/context overrides and Podman connection/provider selection |
| Compose disappears after Desktop removal | Install an independently approved Compose provider and verify its exact executable path/version |
| Registry access fails after Desktop removal | Inspect credential-helper references; authenticate through approved tooling without printing tokens or deleting unrelated credentials |
| Podman prompts for an image registry | Resolve the intended fully qualified image name; do not globally weaken registry policy |
| Registry/package TLS fails | Check proxy and trusted CA setup on host, machine, builder and image separately; never disable TLS verification |
| VPN blocks VM networking | Diagnose DNS/routes first; Podman WSL user-mode networking is an opt-in change affecting other WSL distributions |
| Windows host service is unreachable | Verify [the Windows listener and WSL route](#windows-development-listeners-on-wsl-nat) independently of host alias resolution. |
| Mount is missing or becomes a directory | Check source existence, file/directory type and host-to-VM path translation before startup |
| Named volume appears empty | Check engine, project/volume identity and rootful/rootless connection; stores are separate, not automatically migrated |
| Buildx command or Dockerfile flag fails | Check the selected builder's real capabilities; Podman's compatibility alias is not full Buildx |
| Build succeeds but Compose pulls another image | Check local image name, target store, build output/export and pull policy |
| Dev Container opens but nested engine access fails | Verify the inside-container CLI and approved socket mapping independently of host launch |
| GPU profile parses but cannot start | Verify provider, host hardware/driver, machine toolkit/CDI and Compose device support; do not silently fall back to CPU |
| WSL GPU device exists but `nvidia-smi` is missing | Check the standard WSL tool location and follow [GPU setup](setup.md#nvidia-gpu-on-wsl2); command discovery alone does not establish driver absence |
| WSL `binfmt_misc` listing reports too many symbolic links | Compare actual rootless foreign-image execution before changing mounts or registrations; see the [upstream WSL automount issue](https://github.com/podman-container-tools/podman/issues/28174) and [foreign-architecture checks](compatibility.md#foreign-architecture-checks) |

For registry TLS problems, use the existing package-feed guidance only when its scope actually
applies. Credentials and private feed coordinates stay out of public guidance and diagnostics.

Rootful switching changes the visible Podman store. Do not use it as an automatic workaround for
bind permissions or missing data. Global relabeling, writable mounts, privileged mode and API-socket
exposure all require deliberate justification and approval.

VS Code documents selecting `podman` through `dev.containers.dockerPath`; alternate CLIs are not
officially supported. Change user settings only with approval and test Features, lifecycle scripts,
non-root ownership and socket access. Do not assume Docker-outside-of-Docker works unchanged.

Use bounded redacted logs and process exit codes. A health check may prove a service is listening
without proving credentials, migrations, protocol connectivity or the intended application adapter.

## Windows Development Listeners on WSL NAT

On a rootless WSL machine, a name resolving inside a container does not imply that the
Windows loopback interface is reachable. Ask before changing listeners, networking or firewall
rules. Do not expose a loopback-only service to the LAN.

1. Read `ip -4 route show default` in the selected machine. Confirm the gateway matches the
   Windows WSL virtual adapter's IPv4 address with `Get-NetIPAddress`. Stop if the route is
   ambiguous or the network uses another mode. Rediscover the address after restarts.
2. Compare a temporary loopback-only listener with one bound **only** to that adapter on
   an ephemeral port. Use synthetic data. Check `Get-NetTCPConnection` for the exact listener
   address and port. Reject wildcard or LAN bindings. Other WSL clients can still reach that
   interface; it is not authentication or per-container isolation.
3. Verify the host response, then pass `--add-host "win-dev.test:$gateway"` to the test
   container with the verified address. Check `getent hosts win-dev.test`, then fetch
   `http://win-dev.test:<port>/` without a proxy and with a short timeout. Compare the body,
   not just the status. In the verified NAT case both names resolved, but only the adapter
   binding returned the expected body. Changing the alias cannot fix a loopback-only listener.
4. Stop the owned listener and verify its port is no longer listening. If blocked, report
   the limitation rather than opening the firewall or changing the WSL network globally.

## Owned Native Dependency Probes

For approved native dependency diagnostics on Windows, detached children can inherit redirected
pipe handles. Use file-backed stdout/stderr, bound the launcher/root-process wait and separately
verify the owned service PID and protocol readiness; do not await `ReadToEnd` indefinitely merely
because the launcher exited. Record exact resource ownership before startup.

For cleanup, verify executable, PID and command/data-directory identity, normalizing native
slash-form paths before comparison. Stop only the exact task-owned processes and remove only their
owned files after exit; preserve pre-existing services, shared caches and unrelated resources.
Readiness failure never authorizes a shared restart or pruning.

## Official References

* [Machine settings and storage separation](https://docs.podman.io/en/latest/markdown/podman-machine-set.1.html)
* [Docker-compatible API security](https://docs.podman.io/en/latest/markdown/podman-system-service.1.html)
* [Windows Docker API compatibility](https://podman-desktop.io/docs/migrating-from-docker/managing-docker-compatibility)
