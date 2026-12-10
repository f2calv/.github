# AppHost Alignment Reference

Use this matrix to compare composition roots without assuming identical applications need
identical hosts. Load the linked topic only when its concern is involved.

## Preferred File Roles

| File | Responsibility |
| --- | --- |
| `Program.cs` | Forward arguments and entry assembly; expose the test marker when required |
| `AppHost.cs` | Show lifecycle orchestration in execution order |
| `AppHost.Features.cs` | Register application features, workers and shared prerequisites |
| `AppHost.WebApi.cs` | Register controllers, API policies, serializers and documentation |
| `AppHost.Endpoints.cs` | Apply middleware and map endpoints in execution order |
| `AppHost.HostFeatures.cs` | Optional derived host switches shared by later phases |
| `AppHost.Grpc.cs` | Optional gRPC/Kestrel registration when substantial |
| `AppHost.Mcp.cs` | Optional MCP registration/mapping when substantial |
| `AppHost.<Mode>.cs` | Optional finite or specialized host mode with a distinct lifecycle |

Do not create every file in every application. A partial exists only when it makes a real concern
easier to inspect and test. Follow [feature and transport composition](./feature-and-transport-composition.md)
for ownership, [host modes](./host-modes.md) for non-daemon paths, and
[lifecycle and outcomes](./lifecycle-and-outcomes.md) for execution order and cleanup.

## Audit Matrix

| Concern | Evidence to record |
| --- | --- |
| Entry points | Executables, forwarded arguments, entry assembly, process result |
| Special modes | Migration, ingestion, finite jobs, interactive console, help/version |
| Argument precedence | Host-only parsing/removal, CLI override precedence, configuration arguments |
| Configuration | Providers, ordering, secret store, rebinding, validation |
| Logging | Bootstrap logger, pipeline owner, provider replacement, level layers, request-summary position, runtime control, flush |
| Infrastructure | Time, cache, database, HTTP clients, shared singletons |
| Observability | Resource identity, meters, sources, exporters, sensitive-data policy |
| Features and roles | Selection, defaults, unknown values, prerequisites, workers |
| Web API | Controllers, discovery gating, auth, serialization, OpenAPI |
| MCP | Feature gate, tools/prompts, auth, Origin policy, route |
| gRPC | Services, ports, protocols, reflection, client/server roles |
| Middleware | Exact order and conditional branches |
| Endpoints | Routes per supported role; disabled-surface behavior |
| Health | Liveness, readiness, external dependencies, response shape |
| Shutdown | Timeout, cancellation, draining, disposal |
| Failure | Expected finite completion, unexpected faults, exit behavior |
| Tests | Startup compositions, endpoint inventory, missing dependencies |

## Alignment Decisions

For each difference, classify it:

| Classification | Action |
| --- | --- |
| Accidental drift | Align in the application |
| Application contract | Retain and document |
| Reusable primitive | Consider shared package extraction after two consumers |
| Protocol concern | Defer to the protocol-specific skill |
| Deployment concern | Preserve locally and coordinate with container/Helm guidance |
| Unproven abstraction | Keep local until evidence improves |

## Minimum Acceptance Cases

Use the [validation checklist](./validation.md#minimum-acceptance-cases); it owns the acceptance
rules for all scenarios below.

## Scenario Catalogue

| Scenario | Detailed contract |
| --- | --- |
| Multiple thin entry points | [Entry assembly and invocation](./host-modes.md#multiple-thin-entry-points) |
| Feature composition | [Stages and role inputs](./feature-and-transport-composition.md#feature-composition) |
| Finite migration or administrative mode | [Mode precedence and execution](./host-modes.md#finite-migration-or-administrative-mode) |
| Worker-only or ingestion mode | [Operational-only surface](./host-modes.md#worker-only-or-ingestion-mode) |
| Interactive Generic Host | [Console lifecycle](./host-modes.md#interactive-generic-host) |
| CLI parser host | [Lazy command dependencies](./host-modes.md#cli-parser-host) |
| Build-conditional host contract | [Debug/Release behavior](./host-modes.md#build-conditional-host-contract) |
| Conditional transport surface | [Registration/mapping agreement](./feature-and-transport-composition.md#conditional-transport-surface) |
| Shared infrastructure deduplication | [One prerequisite owner](./feature-and-transport-composition.md#shared-infrastructure-deduplication) |
| Shutdown policy parity | [Budgets and orchestration](./lifecycle-and-outcomes.md#shutdown-policy-parity) |
| Failure and process results | [Failure boundaries](./lifecycle-and-outcomes.md#failure-and-process-results) |

## Shared-Package Extraction Gate

Move code to a shared hosting package only when:

- at least two applications execute equivalent behavior;
- inputs/defaults, configuration/validation timing, lifetimes, middleware/endpoint order, failure/
  cancellation behavior, health meaning, logs/metrics/traces and test seams agree;
- required dependencies are acceptable to every consumer;
- application policy can remain outside the shared API;
- tests can prove the primitive independently;
- extraction removes more complexity than it adds;
- versioning and rollout can follow the normal producer-to-consumer release train.

Otherwise retain aligned application-local code. Repetition in a composition root can be cheaper
and safer than a shared abstraction with branching policy.
