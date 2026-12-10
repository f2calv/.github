---
name: dotnet-efcore
description: 'Design, implement, audit and troubleshoot Entity Framework Core data access, DbContext lifetimes and factories, mappings, PostgreSQL/Npgsql, LINQ performance, read/write separation, projection consistency, tracking, tenant isolation, transactions, concurrency, SQL, seeding, migrations and rolling schema deployments. Use for any EF Core change beyond a package bump, including model drift, provider-backed tests and database/cache consistency.'
argument-hint: '[audit|model|query|migration|diagnose] [path or context]'
---

# EF Core Data Access

Centralize reusable EF Core knowledge without turning one application's persistence choices into
universal architecture. Follow the real provider, model and transaction boundaries before changing
code; verify generated SQL and database behavior rather than trusting LINQ or a passing build alone.

## Authorities and Progressive Loading

| Concern | Authority |
| --- | --- |
| Mapping and schema-safety invariants | [EF Core instructions](../../instructions/dotnet.efcore.instructions.md) |
| Lifetimes, factories, provider setup, mappings and tenancy | [Contexts and models](./references/contexts-and-models.md) |
| Read shapes, tracking, performance, writes, concurrency, SQL and cache boundaries | [Queries and writes](./references/queries-and-writes.md) |
| Scaffolding, seeding, expand/contract, deployment and provider-backed validation | [Migrations and validation](./references/migrations-and-validation.md) |
| Configuration and credentials | [Configuration instructions](../../instructions/dotnet.configuration.instructions.md) |
| Test structure and execution approval | [Testing instructions](../../instructions/dotnet.testing.instructions.md) |
| Redis cache implementation and invalidation | [Redis data access](../dotnet-redis/SKILL.md) |
| Major-version release research and package propagation | [.NET upgrade](../dotnet-upgrade/SKILL.md), [.NET release train](../dotnet-release-train/SKILL.md) |

Load only the relevant references. Keep MCP/HTTP authorization and output contracts, deployment
orchestration, general C# style and test-runner mechanics in their owning instructions/skills.
This skill owns EF-specific procedures, not a second copy of those rules.

The [bootstrap example](./examples/bootstrap-without-hasdata.md) demonstrates separating a
large dataset from the model, PostgreSQL insert-if-missing semantics, preservation of operator
edits and the checks required when replacing existing `HasData`.
The [read/write projection example](./examples/read-write-projections.md) contrasts transactional
read-your-write behavior with a deliberately eventual projection, including races and replay tests.

## Modes and Safety Boundaries

- `audit`: inspect and report without edits or database execution.
- `model`, `query`, `migration`: implement the requested change and directly related wiring,
  documentation and test code. Confirm ambiguous schema, transaction or public-contract choices.
- `diagnose`: trace a reported symptom to its query, provider, lifetime, schema or concurrency
  cause. Start with source and existing sanitized evidence.
- Scope to the named repository/context/feature. Follow existing shared helpers before adding a
  repository abstraction, custom unit of work, upsert framework or parallel persistence path.
- A code request is not permission to connect to a live database, apply migrations/backfills,
  create/drop databases, inspect application rows, run `EXPLAIN ANALYZE`, or deploy. Ask for the
  exact environment and operation before such actions. Even diagnostic queries can expose data,
  acquire locks or execute writes.
- Ask before builds and tests, including EF CLI operations that build or initialize the host.
  Inspect design-time startup first: apparently offline EF commands can start hosted services,
  access secrets or execute application initialization.
- Never print resolved connection strings, SQL parameter values, tenant identifiers or record
  contents. Keep sensitive-data logging disabled in shared environments; use synthetic examples
  and sanitized diagnostics. A provider exception can itself contain sensitive values.

## Workflow

1. **Map the executed persistence path.** Follow the
   [boundary inventory](references/persistence-workflow.md#1-map-the-existing-persistence-boundary)
   before proposing model, query or migration changes.
2. **Choose the smallest correct intervention.** Apply the
   [change-selection matrix](references/persistence-workflow.md#2-select-the-smallest-correct-change)
   to establish invariants, competing writers, consistency and rollout prerequisites.
3. **Implement through existing ownership.** Follow the
   [implementation procedure](references/persistence-workflow.md#3-implement-through-the-existing-boundaries)
   and load only the matching context/model, query/write or migration reference above. For persisted
   projections, use the queries reference's read/write section and the projection example.
4. **Verify the exact contract with approval.** Apply the
   [verification and reporting procedure](references/persistence-workflow.md#4-verify-the-exact-contract),
   including real-provider semantics and historical-schema fixtures where required.

## Maintaining This Skill

- Revisit guidance when EF Core, `dotnet-ef`, Npgsql or the database server changes its supported
  versions, query translation, JSON/complex-type mapping, concurrency or migration behavior.
  Use the upgrade skill for release-specific highlights rather than embedding a second release log.
- Recheck CLI options, design-time startup, migration locking, seeding invocation and deployment
  runner behavior against the actual tool/provider version before use.
- Watch migration designer/snapshot size and indirect `HasData` sources during use; evolve the
  seed-payload gate when new ways of embedding or overwriting runtime-owned data are discovered.
- Fold new reusable implementation lessons into the matching reference; preserve application
  policies and private provenance in their own repositories. A single implementation is evidence,
  not a reason to mandate its factory, lock or cache architecture everywhere.
- Keep invariants in the scoped instruction file and procedures here. Amend or move the existing
  authority rather than duplicating migration, query, cache or test guidance across skills.
- Keep the bootstrap example consistent with the supported seeding runners and provider semantics;
  illustrative SQL and acceptance cases must not be presented as executed migration evidence.
- Revisit projection examples when persistence, delivery or recovery semantics change; preserve the
  distinction between read/write separation, derived state, audit history and actual event sourcing.
