---
name: dotnet-webapi
description: 'Create, migrate and validate ASP.NET Core controller Web APIs, TypedResults, DTO services, authorization, validation, streaming and OpenAPI response metadata. Use when modifying controllers, HTTP contracts, minimal-to-controller migrations or bounded Controller/Minimal API contract comparisons.'
---

# ASP.NET Core Web API

Build thin controller APIs with explicit HTTP semantics and verified documentation. Standardize
team-owned JSON APIs on `TypedResults`, string enum values and validation Problem Details.
Controllers remain the application default rather than following the minimal-API template trend.
MVC `ActionResult<T>` is reserved for an explicit output-formatter/content-negotiation requirement.
For explicitly approved Native AOT hosts, use [dotnet-aot](../dotnet-aot/SKILL.md) and supported
Minimal APIs instead; do not apply the controller conversion workflow or MVC-only registration.

## Authorities

- [Web API instructions](../../instructions/dotnet.webapi.instructions.md) own controller boundaries
  and metadata conventions.
- [C# instructions](../../instructions/dotnet.csharp.instructions.md) own types, DI, cancellation,
  logging and errors. Do not introduce an interface solely because a type is a service.
- [Testing instructions](../../instructions/dotnet.testing.instructions.md) own test approval and
  fixtures. Use the test-platform skill for the repository's runner.
- [REST Client skill](../tooling-rest-client/SKILL.md) owns request-file layout and secret handling.
- [gRPC skill](../dotnet-grpc/SKILL.md) owns RPC contracts, HTTP/2 transport and stream recovery;
  HTTP result and OpenAPI conventions here do not apply to gRPC services.
- [Logging skill](../dotnet-logging/SKILL.md) owns request summaries, level policy and the
  exception-event contract; controllers add no request or outcome logging.

These repository-owned authorities take precedence over conflicting generic/plugin defaults.
Do not edit a generated plugin installation to store shared conventions.

The [contract details](references/contract-details.md) hold the JSON enum, response metadata,
caching, authorization, versioning and DTO validation rules the instructions summarise.

## Workflow

1. **Establish the existing wire contract.** Use the
   [contract inventory](references/controller-workflow.md#1-establish-the-contract) before editing
   endpoints or converting Minimal APIs.
2. **Place each responsibility at its owning layer.** Apply the
   [responsibility matrix](references/controller-workflow.md#2-place-responsibilities) to controllers,
   services, outcomes, host registration and errors.
3. **Choose results and prove metadata.** Follow
   [results, JSON options and validation](references/controller-workflow.md#3-choose-results-and-metadata),
   using the [controller example](references/controller-example.md) and, for multi-branch mutations,
   the [typed outcome extension](examples/typed-outcomes.md).
4. **Preserve security, errors and streaming semantics.** Apply the
   [security/error/streaming procedure](references/controller-workflow.md#4-wire-security-errors-and-streaming),
   including endpoint-scoped exception handling and non-JSON Accept headers.
5. **Verify the actual HTTP and generated documentation.** Follow
   [verification and request-collection reconciliation](references/controller-workflow.md#5-verify-documentation-and-behavior)
   with the applicable execution authorization. Consult the reference's
   [official sources](references/controller-workflow.md#sources) for the target framework.

## Executable Comparison

The [compilable HTTP contract fixture](examples/http-contract/README.md) implements equivalent MVC
and explicit feature-group Minimal adapters over one HTTP-neutral service. Its shared black-box
suite checks lookup, named creation Location, domain invalid/conflict outcomes, synthetic content
and disabled routes. Keep its SDK, packages and invocation commands together inside the example.

For AOT-enabled named-route results, use `RouteValueDictionary` instead of anonymous route objects;
the latter trigger IL2026 under the fixture's .NET 10 trimming analysis. Preserve Location semantics
and verify the published artifact using the same HTTP cases. Keep deployment compatibility gates
in the Native AOT skill rather than treating this example as whole-application proof.

The recorded managed checks pass, but native execution is blocked by a missing platform linker.
The fixture omits authentication, OpenAPI and framework validation generators; it does not establish
those gates or change the controller default. A broader framework choice remains an investigation.

## Maintaining This Skill

- Recheck controller typed-result metadata inference, API Explorer and generator behavior on framework upgrades.
- Recheck HTTP/MVC string-enum option alignment and generated schemas when serializer registration changes.
- Recheck first-party OpenAPI package requirements, XML source-generator support and named-route APIs.
- Recheck handled-exception telemetry defaults and streaming serialization/cancellation semantics.
- Keep the worked example aligned with shared controller and service-boundary instructions.
- Verify the outcome extension's actual media types, named Location and inferred response metadata
  when framework behavior changes; do not infer wire behavior from DTO names.
- Rebuild the compilable comparison and rerun its shared HTTP suite after SDK, package, generated
  metadata or named-route changes; distinguish managed checks from published native execution.
