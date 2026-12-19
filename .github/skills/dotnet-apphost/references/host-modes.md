# Host Modes

Use this reference to select the lifecycle contract for entry points, finite operations, worker-only
hosts, interactive consoles and parser-owned tools.

## Local Web Ports

Use HTTP `5000` and HTTPS `5001` for the first native .NET web host. For simultaneous hosts,
allocate consecutive even/odd HTTP/HTTPS pairs in `5000`-`5099`, such as `5002`/`5003`, and
record the allocation in each host's launch profile. Check listeners before allocating; never
stop another process or silently choose a different port. Keep OIDC browser origins on HTTPS.

Containers listen on HTTP `8080` internally; independently allocate host-published ports without
colliding with native hosts. TLS termination and public ingress ports remain deployment concerns.
These are defaults, not a reason to migrate unrelated repositories during another task.

When changing a host's ports, update its launch profile and directly dependent clients, CORS
origins and documentation together. Confirm the identity registration's exact HTTPS sign-in and
sign-out callback URIs before starting an authenticated browser flow. Preserve deployed callbacks,
and obtain approval before modifying the registration. Do not copy real registration identifiers
or private deployment origins into tracked examples.

## Multiple Thin Entry Points

One shared AppHost can serve several entry assemblies or launch profiles. Verify that each entry:

- forwards the original arguments;
- passes its own entry assembly when configuration or user secrets depend on it;
- selects only its intended feature/role profile;
- preserves its process result and deployment invocation.

Do not require every entry point to expose a `Program` marker. Add one where an integration-test host
or another consumer needs it.

## Finite Migration or Administrative Mode

For Kubernetes-hosted EF Core applications, prefer one externally orchestrated migration Job using
the same immutable application image and a finite `--migrate` mode. Use an Argo CD PreSync hook or
equivalent release gate when schema must precede daemon rollout. Do not run migration from every
application replica or from one init container per replica.

The finite mode:

- parses and removes host-only arguments before ordinary configuration binding;
- overrides configured role selection only according to a documented precedence rule;
- rejects combination with daemon roles;
- registers only migration/administrative dependencies;
- builds a disposable host scope when DI is needed;
- does not start unrelated workers or transports;
- does not expose a Service or HTTP probes;
- completes with an explicit success/failure process result.

For a dedicated `AppHost.Migrate.cs`, keep the application-local helpers in lifecycle order:

| Helper | Responsibility |
| --- | --- |
| `ParseMigrationMode` | Return configuration arguments and the exact `--migrate` selection; remove only that mode argument |
| `ApplyMigrationOverride` | Apply the override to typed feature configuration without mutation, then return its validated effective role set |
| `AddDatabaseMigration` | Register the scoped migrator and its options here; reuse only general persistence registration for database prerequisites |
| `RunDatabaseMigrationAsync` | Create an owned async scope here, resolve the migrator and await it with the supplied cancellation token |

Keep the conditional migration branch in `AppHost.cs`: register dependencies, build a disposable
host, await migration without starting it or mapping endpoints, then return success. Let failures
reach the existing top-level failure boundary. Preserve configuration, logging and telemetry order.
Other finite modes own their argument handling; do not hide their filtering inside the migration parser.

Keep migration-specific registration and scoped execution in this partial, not in extension-method
wrappers or general database registration. The database migrator owns schema/data operations; the
partial owns composition and execution. Use the same helper signatures and block structure across
applications; only their role identifiers, migrator types and required dependencies should differ.

Apply `--migrate` before validating daemon-role selections, so unrelated invalid roles do not block
the finite job. Normal daemon selection still validates, and database/configuration prerequisites
remain required. Bind configured roles without eager data-annotation validation before this
override; an eagerly validating bind-and-get helper would bypass the intended precedence.
Preserve required configuration sections and application-specific defaults. Effective selection
must explicitly reject null, empty, whitespace-only and separator-only strings before checking
unknown names and incompatible combinations. When migrating an existing host to this precedence,
confirm the behavior change and test both explicit override and normal rejection without mutating
configured roles, including the configuration-bootstrap path rather than only the typed helper.
Keep existing configured migration-role identifiers; do not rename them to match the CLI argument.

See the [finite migration example](../examples/finite-migration.md) for typed selection and scope
ownership, and [process outcome example](../examples/process-outcome.md) for the failure boundary.

## Worker-Only or Ingestion Mode

A worker-only role may build an ASP.NET host for health/status endpoints while omitting the runtime
API. Verify that unrelated controllers, MCP tools, frontend assets and services are absent, not
merely unused.

## Interactive Generic Host

An interactive console can use `Host.CreateApplicationBuilder` instead of `WebApplicationBuilder`.
Verify Ctrl+C cancellation, host disposal, output/log separation and exit results. Do not align it
to an ASP.NET host merely because another application's console is a web-hosted feature role.

## CLI Parser Host

A finite CLI may use a parser-owned dispatch lifecycle. Keep help/version and syntax failures from
constructing credentials or external clients. Defer validation and service resolution when the
selected command does not need them. Use the [CLI skill](../../dotnet-cli/SKILL.md) for command semantics.

## Build-Conditional Host Contract

When a Debug-only runtime configuration or source-reference mode exists:

- make the build constraint explicit;
- fail with an actionable message in unsupported builds;
- test both supported Debug behavior and Release refusal;
- avoid a silent fallback with different security or persistence semantics.
