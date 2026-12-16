---
name: dotnet-apphost
description: 'Design, align, refactor, audit or troubleshoot .NET application bootstrapping and AppHost composition: thin Program entry points, configuration/logging/telemetry ordering, feature and role registration, finite migration and ingestion modes, interactive consoles, Web API/MCP/gRPC wiring, middleware and endpoint order, health, shutdown, process results and host tests. Use for AppHost.cs, Program.cs and cross-application bootstrap consistency. CLI parsing belongs to dotnet-cli and DI lifetimes to dotnet-dependency-injection.'
argument-hint: '[design|apply|audit|diagnose] [application or host concern]'
---

# .NET Application Host

Keep application startup readable, testable and application-owned. Align composition roots without
turning intentional differences into one hidden framework.

## Authorities and Resources

- Follow the shared [.NET](../../instructions/dotnet.instructions.md),
  [C#](../../instructions/dotnet.csharp.instructions.md),
  [configuration](../../instructions/dotnet.configuration.instructions.md) and
  [testing](../../instructions/dotnet.testing.instructions.md) instructions.
- Use [dependency injection](../dotnet-dependency-injection/SKILL.md) for lifetimes, aliases,
  factories, scopes and disposal; [modular monolith](../patterns-modular-monolith/SKILL.md) for
  module/role boundaries and replica ownership.
- Use [Web API](../dotnet-webapi/SKILL.md), [gRPC](../dotnet-grpc/SKILL.md),
  [MCP](../dotnet-mcp/SKILL.md), [CLI](../dotnet-cli/SKILL.md) and
  [background pipelines](../dotnet-background-pipelines/SKILL.md) for protocol and worker details.
  This skill owns their composition into the application host.
- Use [logging](../dotnet-logging/SKILL.md) for level policy, layers and request summaries;
  [EF Core](../dotnet-efcore/SKILL.md) for schema migration correctness and
  [Helm](../kubernetes-helm/SKILL.md) for the external migration Job contract.
- Start with the [alignment matrix and file roles](./references/apphost-alignment.md).
  Load only the detailed references needed for the selected concern:

  | Concern | Reference or example |
  | --- | --- |
  | Bootstrap ordering, provider precedence, cleanup and process results | [Lifecycle and outcomes](./references/lifecycle-and-outcomes.md) |
  | Feature stages, transports, derived state and worker ownership | [Feature and transport composition](./references/feature-and-transport-composition.md) |
  | Local web ports, migration, ingestion, consoles, CLIs and build-conditional behavior | [Host modes](./references/host-modes.md) |
  | Acceptance cases, execution boundaries and report | [Validation](./references/validation.md) |
  | Daemon/finite exit semantics and child-process checks | [Process outcome example](./examples/process-outcome.md) |
  | Typed migration override and owned finite execution | [Migration example](./examples/finite-migration.md) |

## Modes

| Mode | Outcome |
| --- | --- |
| `design` | Propose bounded AppHost/file-role alignment without editing |
| `apply` | Refactor the requested host while preserving its runtime contract |
| `audit` | Report the effective bootstrap, differences, risks and missing coverage |
| `diagnose` | Trace one startup, DI, middleware, endpoint, health, shutdown or exit failure |

Ask when the mode is ambiguous and the difference would change whether files are edited.

## Workflow

1. Establish ownership before editing: repository instructions, branch/worktree, executable entry
   points, composition assembly, tests, deployment invocation, Docker entrypoint, role configuration
   and shared package versions. Test executables are not application roots unless they own a host.
   Treat current workspace branches as authoritative during parallel work; do not edit another
   session's dirty files unless the intended integration is unambiguous or normalize unrelated work.
2. Trace the [effective lifecycle](./references/lifecycle-and-outcomes.md#execution-order), not file
   names: mode arguments, providers and snapshots, logging, infrastructure, telemetry, effective
   roles, dependency-ordered feature/transport registration, supervision, build, middleware,
   mapping, execution and cleanup. Record the state passed between phases.
3. Use the [alignment matrix](./references/apphost-alignment.md) to classify movement/naming separately
   from lifecycle, registration, middleware, endpoint, configuration/role or failure/exit changes.
   Preserve behavior for file-only movement; obtain confirmation when an external or operational
   contract changes, supported by evidence and focused tests.
4. Apply the smallest useful shape: tiny entry point, visible orchestration and focused concern/mode
   partials. Follow [feature/transport ownership](./references/feature-and-transport-composition.md)
   and the selected [host-mode contract](./references/host-modes.md). Do not acquire unused
   controllers, transports or state merely for visual uniformity.
5. Reuse shared primitives first, but extract only after
   [two consumers have matching semantics](./references/apphost-alignment.md#shared-package-extraction-gate).
   Shared packages must not know application feature names, domain policy or endpoint inventories.
6. Update dependent surfaces together: entry points/partials, project references/global usings,
   configuration/options, role constants/validation, discovery/API docs/routes, health/probes,
   host tests and application documentation. Preserve WebApplicationFactory markers/accessibility
   and Debug source/Release package contracts.
7. Follow [validation and reporting](./references/validation.md): ask before builds/tests, prove
   affected supported compositions and actual outcomes, and distinguish static evidence from
   observed execution. Do not commit, push, publish or deploy without separate authorization.

## Maintaining This Skill

- Fold verified cross-application lessons into the owning reference; keep one owner per rule.
- Keep protocol-specific detail in the linked skills.
- Extend the relevant example and acceptance cases when a host mode reveals a reusable distinction.
- Recheck provider ordering, host disposal, test-host abortion and background-failure behavior when
  hosting packages or .NET change.
- Do not add a second AppHost skill until repeated use demonstrates a genuinely separate workflow.
