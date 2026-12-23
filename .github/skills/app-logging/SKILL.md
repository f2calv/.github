---
name: app-logging
description: 'Design, audit, tune or troubleshoot operational logging across .NET, Python and Rust: event budgets, request summaries, structured fields, filtering, privacy, duplicates and telemetry forwarding. Use when logs are too noisy, too quiet, duplicated or leak data; select the runtime reference for implementation. Language instructions own message syntax and hot-path mechanics.'
argument-hint: '[design|apply|audit|diagnose] [application or symptom]'
---

# Application Logging

Make operational logs useful at the default level without drowning out the signal. Apply the same
observable event and privacy contract across runtimes, using their idiomatic mechanisms rather than
assuming their level names, field casing or filtering pipelines are interchangeable.

## Authorities and Resources

- The [level policy](references/level-policy.md) owns the workload budgets and failure transitions.
- Read the applicable runtime reference before implementation: [.NET](references/dotnet.md),
  [Python](references/python.md) or [Rust](references/rust.md). For another language, inspect its
  actual logging pipeline and apply the shared contract without inventing equivalent APIs.
- Follow the matching [C#](../../instructions/dotnet.csharp.instructions.md),
  [Python](../../instructions/python.instructions.md) or
  [Rust](../../instructions/rust.instructions.md) instructions for language-specific conventions.
  The [workflow instructions](../../instructions/workflow.instructions.md#credential-handling)
  own privacy and operator-diagnostics boundaries.
- For .NET use [AppHost](../dotnet-apphost/SKILL.md) for registration,
  [Web API](../dotnet-webapi/SKILL.md) for the HTTP boundary and
  [performance](../dotnet-performance/SKILL.md) for measured hot paths.

## Modes

| Mode | Outcome |
| --- | --- |
| `design` | Propose the event set, levels and configuration without editing |
| `apply` | Implement the agreed contract |
| `audit` | Report noise, gaps, duplicates, leaks and configuration drift with evidence |
| `diagnose` | Explain why an event is missing, duplicated or unexpectedly present |

## Workflow

1. Trace the executed pipeline: bootstrap and owner, sources, propagation, filters and thresholds,
   destinations and forwarding, context and enrichment, request middleware, configuration
   precedence and which settings change without a restart. Identify every effective gate, not only
   the application minimum.
2. Apply the [event budget](references/level-policy.md): information scales with work and state
   changes, repeated failures log transitions and recovery, and each exception is logged once at
   the handling boundary. Aggregate high-volume work; sample only measured high-volume debug events.
3. Use stable messages and structured, privacy-safe fields. Do not log secrets, third-party user
   identifiers or content, raw paths, queries, headers, cookies or bodies. Inspect automatic
   context, enrichers, exception text and exported records as well as explicit arguments.
4. For HTTP, emit one completion summary at the outer request boundary with method, matched route
   template, status and elapsed time. Apply the level policy, suppress duplicate framework request
   lines and keep the exception event at its handling boundary. Do not enable body or header logging
   by default. Verify exception handling and streaming behavior in the chosen framework.
5. Apply the runtime reference to filters, propagation, context and delivery. Keep one pipeline
   owner and one console writer; avoid duplicate forwarding. Use structured machine output and
   readable interactive output with consistent properties. Use code defaults unless configuration
   deliberately overrides them. Runtime verbosity changes need an authorized, typed, time-bounded
   switch on the actual pipeline that returns to the startup baseline.
6. Align event meaning, safe field concepts, request outcomes and filtering behavior across
   languages. Preserve established language-specific field naming and runtime levels; where a
   common exported schema is required, define and test explicit mappings at the export boundary
   rather than silently renaming existing fields or inventing unsupported severity levels.
7. Prefer existing shared helpers when they implement the contract. Compare patterns across
   languages and backport a demonstrated improvement only when it has a real consumer, preserves
   behavior and meets the local performance and privacy rules. Do not add a generic extension
   solely for syntactic parity.

## Validation and Reporting

Ask before running tests or starting hosts. Prefer isolated in-process tests with captured records
from the real configured pipeline. Verify one request summary without raw identifiers or secrets,
including automatically attached properties; suppression of successful probes and static files;
one exception event without a duplicate stack in the summary; a generated debug event dropped at
information and emitted at debug through the real pipeline, including effective overrides and
destination thresholds;
startup, work, cancellation, failure and shutdown; and exactly one delivery to each destination.
Test any implemented runtime switch through expiry and forwarding through the actual provider.
For broad privacy or level-guard sweeps, also run the existing duplication and cognitive-complexity
checks. Distinguish fake capture from live collector or provider conformance.

Report the pipeline and effective gates, workload budget, configuration changes, privacy findings,
validation run and not run, and remaining gaps. Do not commit, push, publish, deploy or raise
production levels without separate authorization. Never increase verbosity to flush a buffering
proxy or make a log viewer look busy.

## Maintaining This Skill

- Recheck runtime references when logging APIs, filtering, context propagation or exporters change.
- Fold verified cross-language noise, privacy and delivery lessons into the shared policy; keep
  runtime mechanics and examples in the corresponding reference.
- Compare behavior and acceptance cases across runtimes when a common event contract changes.
