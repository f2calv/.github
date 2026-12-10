# Feature and Transport Composition

Use this reference when changing role registration, protocol ownership, shared prerequisites or
background supervision.

## Composition Shape

Prefer a tiny Program delegating to an application-owned AppHost, one visible orchestration method,
focused partials for large concerns, early-return role helpers, explicit transport/endpoint wiring,
shared primitives and typed local state when several later phases need the same derived switches.
Use a mode partial when a distinct lifecycle would obscure the main orchestration.

Avoid Startup/UseStartup, inheritance-based hosts, generic module frameworks introduced only to
reduce line count, one AddEverything hiding roles/surfaces, assembly scanning where explicit
registration is practical, BuildServiceProvider during registration, static mutable startup state,
and moving domain policy into shared hosting packages.

## Feature Composition

Use `AppHost.Features.cs` for role-gated application services, workers, shared prerequisites and
background supervision. Use `AddFeatures(builder, enabledFeatures, ...)` for role composition and
`AddBackgroundFeatures(builder, enabledFeatures)` for late feature registration and supervision.
Treat the validated role set as read-only; retain concrete parameter types where private-helper
analyzers require them. Put genuine application dependencies after the role set. Retain an existing
derived host-state return where later wiring needs it; do not invent one for signature symmetry.
Prefer small per-role helpers that return early when disabled.

Keep HTTP policies/controllers, frontend and transport setup in their own composition concerns.
Capability-specific helpers may be invoked at their dependency-required position in the feature
pipeline; their actual protocol registration belongs in the corresponding protocol concern.

Preserve registration order when extracting the partial. If authentication or another capability
contributes state needed by feature wiring, keep explicit stages rather than hiding the dependency
inside a callback or moving all registration into one mixed helper. Complete background registration
before adding one supervisor, including transport-owned background companions, and bypass both for
finite migration modes. Preserve existing always-on metadata options: a metadata-only composition
can need supervision even without an ordinary role worker. Reuse application-owned registration
primitives; the partial owns role selection, not their domain implementation.

## Conditional Transport Surface

Registration and mapping must agree for controllers, gRPC, MCP, hubs, Razor Pages and static files.
Treat static files and Razor Pages as endpoint categories during inventory. A disabled feature must
not leave discovery metadata or routes whose dependencies cannot resolve.
Infrastructure-only feature selection is not necessarily a supported launch module. Native
protocol regressions must construct the application's supported host composition; for example,
a SignalR companion may require Web API plus SignalR rather than SignalR alone. Do not weaken
production composition validation to launch an unsupported test host.

For single-host HTTP composition, keep controller discovery, API policies and authentication
registration in `AppHost.WebApi.cs`, with ordered middleware and route orchestration in
`AppHost.Endpoints.cs`. Protocol and frontend concerns retain their own helpers. Apply the shared
[extension-method guidance](../../../instructions/dotnet.csharp.instructions.md#extension-methods)
when consolidating application-owned wiring; preserve backend service implementations and lifetimes.

## Shared Infrastructure Deduplication

When several features require one cache, database, channel, gRPC stack or event-stream owner, use an
application-local idempotent `Ensure*` boundary or equivalent explicit state. Verify one registration
and one owner for every supported feature combination.

## Background Ownership

Prefer `IBgFeature` for a long-running application worker when its registration is owned by an
enabled feature or role. Conditional registration can use `IBgFeature.AlwaysEnabled` when the
reusable worker should not depend on application feature-name constants. Keep startup initializers
as direct `IHostedService` implementations so their failures prevent startup.

Package registration may contribute an always-enabled `IBgFeature`, but the application owns the
supervisor. Install one `FeatureFlagBgService` after all role and package registrations when the
composed service collection contains background features. This supports runtime-only and combined
roles without duplicate supervisors or application feature constants leaking into reusable
packages. Multi-target packages use `BgFeatureNames.AlwaysEnabled`; `IBgFeature.AlwaysEnabled`
remains the net8+ alias.

Keep deliberately non-fatal observers, such as runtime configuration reload adapters, as direct
hosted services when startup application must fail the host but later callback failures should not.
Apply the initial value outside the isolation boundary. For post-start changes, validate and compute
the replacement before mutating live state, catch and log callback failures, and retain the last
valid state.

Follow [failure and process results](./lifecycle-and-outcomes.md#failure-and-process-results) for
workers outside supervision, and [validation](./validation.md) to prove the effective graph.
