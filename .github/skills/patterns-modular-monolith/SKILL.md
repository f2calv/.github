---
name: patterns-modular-monolith
description: 'Design, implement, audit or troubleshoot .NET modular monoliths with one Dockerfile and release image serving multiple configured roles. Use for layered module boundaries, dependency direction, feature-selected modules, workers running singly or together, composition roots, controller/OpenAPI gating, run-once jobs, worker lifecycle, replica ownership, and role-aware health and deployment contracts.'
argument-hint: '[design|apply|audit|diagnose] [module or runtime role]'
---

# Modular Monolith

Build one application artifact and compose its runtime responsibilities deliberately. The same
release image can serve an API, run selected workers, combine compatible responsibilities, or
execute a finite administrative role. A new purpose does not automatically need another project
entrypoint, Dockerfile, image or microservice.

## Scope and Authorities

| Concern | Authority |
| --- | --- |
| Architecture and namespace profile selection | [Architecture patterns](../patterns-architecture/SKILL.md) |
| Feature selection, module composition, worker/API boundaries and role contracts | This skill and [composition reference](./references/composition.md) |
| Integration contracts, provider substitution and adapter semantics | [Ports and adapters](../patterns-ports-and-adapters/SKILL.md) |
| Service lifetimes, factories, aliases and scoped operations | [.NET dependency injection](../dotnet-dependency-injection/SKILL.md) |
| Bounded queues, backpressure, delivery and drain protocols | [.NET background pipelines](../dotnet-background-pipelines/SKILL.md) |
| Finite-command dispatch, help/version and process exit status | [.NET CLI](../dotnet-cli/SKILL.md) |
| Worker lifetime, completion, failure, readiness and role validation | [Lifecycle and operations](./references/lifecycle-and-operations.md) |
| C# wiring, async work and shutdown | [C# instructions](../../instructions/dotnet.csharp.instructions.md) |
| Startup configuration, secrets and reload policy | [Configuration instructions](../../instructions/dotnet.configuration.instructions.md) |
| Dockerfile/profile/platform authoring | [Container images](../containers-images/SKILL.md) |
| Shared build and deployment entrypoints | [Container workflows](../containers-workflows/SKILL.md) |
| Workload/chart rendering and GitOps ownership | [Helm charts](../kubernetes-helm/SKILL.md), [GitOps structure](../gitops-repository-structure/SKILL.md) |
| Leader-only worker ownership | [Leadership election](../dotnet-leadership-election/SKILL.md) |
| Persistence and schema rollout | [EF Core data access](../dotnet-efcore/SKILL.md) |
| Architecture decisions and frontend/API contracts | [ADR authoring](../docs-adr/SKILL.md), [Blazor frontend](../dotnet-blazor/SKILL.md), [.NET Web API](../dotnet-webapi/SKILL.md) |

The [one-image role example](./examples/role-profiles.md) shows an API, worker, combined role and
finite job with concrete startup selections and acceptance cases. It is synthetic guidance, not
a production manifest or a new hosting framework.
The [shared-hosting wiring example](./examples/shared-hosting-wiring.md) shows verified DI and
controller APIs with explicit package/fixture limitations.
The [layered module example](./examples/layered-module-boundaries.md) shows project references,
application-owned ports, cross-module calls and boundary checks without adding deployment tiers.

## Modes and Boundaries

- `design`: inspect current architecture and propose module/role boundaries without edits.
- `apply`: implement the requested module or role, wire relevant surfaces and document its contract.
- `audit`: report source-backed composition, lifecycle and isolation findings without changes.
- `diagnose`: trace one missing endpoint, dependency failure, duplicate worker, unexpected shutdown
  or readiness problem from runtime selection through its owning implementation.
- Scope to the requested application. Preserve its current module granularity and hosting
  mechanism unless changing them is explicitly in scope. A single assembly and multiple module
  assemblies are both valid; a directory name alone does not establish an enforced boundary.
- Do not deploy, run live workers/jobs, apply schema changes, stop replicas or change configuration
  in a shared environment without explicit authorization. Ask before builds and tests.
- Extract reusable lessons, not private feature names, topology or configuration. Verify the
  consumer's pinned shared package exposes the APIs being proposed; a neighboring checkout is
  not proof that a released package contains them.

## Workflow

1. **Trace the actual host and artifact.** Apply the
   [host inventory](references/composition-workflow.md#1-trace-the-existing-host), including executed
   gates, shared-helper semantics and cross-module calls.
2. **Define the supported composition.** Complete the
   [module/runtime-role matrix](references/composition-workflow.md#2-define-the-module-and-runtime-role-matrix)
   before changing selection or ownership.
3. **Compose without accidental coupling.** Apply
   [registration and surface gating](references/composition-workflow.md#3-compose-without-accidental-coupling)
   with the [composition reference](references/composition.md) for startup shapes and layered
   boundary mechanics.
4. **Wire lifecycle and operations deliberately.** Use the
   [lifecycle integration procedure](references/composition-workflow.md#4-wire-lifecycle-and-operations)
   and [lifecycle reference](references/lifecycle-and-operations.md) when combining daemon work,
   finite jobs, readiness or distributed ownership.
5. **Verify supported roles rather than just the image.** Follow the
   [composition acceptance checks](references/composition-workflow.md#5-validate-the-supported-compositions)
   with approval, then report enforced boundaries and unverified live behavior.

## Maintaining This Skill

- Reverify shared hosting APIs, package availability, feature/controller gating and dispatch
  semantics when the hosting library changes; keep observed behavior distinct from desired policy.
- Refresh lifecycle guidance when .NET hosting, exception/exit handling, health probes or
  orchestrator job behavior changes. Preserve role-specific choices rather than universal defaults.
- Keep examples synchronized with the supported configuration contract and marked as illustrative
  until execution is verified; add a focused example only for a genuinely different useful pattern.
- Revisit dependency examples when module ownership, project references or packaging changes;
  keep intended dependency rules distinct from checks actually enforced by the repository.
- Move durable general lessons into the owning reference, while container, leadership, persistence,
  API and configuration procedures remain in their existing authorities.
