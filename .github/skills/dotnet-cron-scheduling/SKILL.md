---
name: dotnet-cron-scheduling
description: 'Create, extract, audit or troubleshoot .NET cron/crontab scheduling: Cronos expressions, UTC and time zones, startup runs, hourly jobs, missed-occurrence coalescing, non-overlap, manual triggers, injected clocks, cooperative deadlines and reusable schedule runners. Use for scheduled background services and periodic reconciliation; use dotnet-leadership-election for distributed ownership and dotnet-background-pipelines for delivery guarantees.'
argument-hint: '[apply|audit|diagnose] [schedule or worker]'
---

# .NET Cron Scheduling

Treat a cron expression as an occurrence selector, not a durable job queue or an ownership mechanism.
Keep timing mechanics reusable and business policy in the consuming application.

## Authorities and Boundaries

- Follow [C# instructions](../../instructions/dotnet.csharp.instructions.md) for cancellation,
  injected time, disposal and logging, and
  [configuration instructions](../../instructions/dotnet.configuration.instructions.md) for binding
  and startup validation.
- Use [leadership election](../dotnet-leadership-election/SKILL.md) when replicas must coordinate.
  Do not duplicate its lease lifecycle, Redis configuration or downstream fencing rules.
- Use [background pipelines](../dotnet-background-pipelines/SKILL.md) for durable admission,
  idempotency, acknowledgement and shutdown. A timer does not supply these guarantees.
- Use [CLI applications](../dotnet-cli/SKILL.md) for finite administrative commands and
  [EF Core](../dotnet-efcore/SKILL.md) for persisted requests, claims and transactional reconciliation.
- Ask before builds/tests, live job execution, deployments or new chargeable work. Implementing
  a timer does not authorize running the operation it schedules.

## Schedule Contract

Inspect the worker, registration, runtime roles, clock, configuration, current scheduler package,
manual entrypoints and tests. Search shared libraries before adding another timer loop.

Resolve these choices explicitly:

| Concern | Contract |
| --- | --- |
| Dialect | Scheduler/parser and version; five-field minutes or explicitly enabled seconds |
| Zone | UTC by default, or an explicitly configured named business time zone and DST policy |
| Startup | No immediate run, or one run after ownership acquisition before regular occurrences |
| Missed runs | Coalesce, catch up with a defined bound, or persist each occurrence durably |
| Overlap | Sequential per job; define how manual requests interact with scheduled runs |
| Ownership | Every replica, one elected owner, or independently owned partitions |
| Failure | Per-run recoverable failures versus faults that stop the owned worker |
| Deadline | Cooperative timeout, awaited cleanup and host termination policy |
| Recovery | Restart/failover behavior and whether an interrupted run resumes or starts anew |

Do not silently replace a fixed-delay interval with wall-clock cron: "one hour after completion"
and "at minute zero every hour" are different contracts.

## Workflow

1. **Establish the schedule contract above.** Record the selected dialect, occurrence policy and
   ownership before changing timing mechanics.
2. **Parse and validate with the runtime's parser.** Apply
   [parser, calendar and zone checks](references/schedule-execution.md#2-parse-and-validate-once)
   before registering recurring work.
3. **Reuse sequential timing mechanics.** Follow
   [runner selection and extraction](references/schedule-execution.md#3-reuse-sequential-timing-mechanics),
   including published-package availability, injected clocks and cooperative deadlines.
4. **Compose all entry paths under the chosen ownership.** Apply
   [startup, manual and distributed execution](references/schedule-execution.md#4-compose-startup-manual-and-distributed-execution)
   for supervised schedules, durable requests, reconciliation and cleanup.
5. **Prove the timing and recovery contract.** Use
   [deterministic verification and reporting](references/schedule-execution.md#5-verify-the-real-timing-contract)
   with approval, distinguishing fake-clock, database-race and live-failover evidence.

## Maintaining This Skill

- Recheck parser semantics and clock/timer limits when upgrading Cronos or .NET.
- Keep shared API guidance aligned with the actual retained frameworks and published availability.
- Fold reusable startup, coalescing, manual-trigger and deterministic-clock lessons into the
  relevant section; keep application schedules and operational incidents in their own repositories.
- Link lifecycle, leadership and delivery authorities rather than copying their rules.
