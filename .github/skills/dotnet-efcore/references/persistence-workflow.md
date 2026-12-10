# Persistence Assessment and Verification

Use this procedure to map the actual persistence boundary, choose a bounded change and verify
its exact contract. The [entry point](../SKILL.md) routes implementation-specific references.

## Workflow

### 1. Map the Existing Persistence Boundary

1. Read repository notes and scoped instructions; inspect worktree changes without overwriting
   unrelated work. Identify actual projects, EF/runtime/provider/design/tool versions, supported
   TFMs and database server capabilities. Verify compatibility instead of matching version numbers.
2. Trace DI registration, context/factory creation, model configuration, stores/services, callers,
   migration assembly/snapshot, design-time creation, schema application, seed paths and tests.
   Record each configured context and provider; an unused `DbSet` or design document is not proof
   of a working persistence path.
3. Establish the unit of work, who disposes it, who calls `SaveChanges`, tenancy/authorization,
   read/write ownership, consistency requirements and source of truth. Distinguish scoped contexts,
   context factories, context pooling and driver connection pooling.
4. Identify external schema deployment, current application/schema compatibility, raw SQL that
   depends on the model, and caches or event publishers affected by commits. Keep private
   repository provenance local; publish only generic lessons in this central skill.

### 2. Select the Smallest Correct Change

| Work | Establish before editing |
| --- | --- |
| New entity or mapping | Nullability, keys, relationships/delete behavior, lengths/precision, provider types, indexes and how existing rows are handled |
| New read | Authorized scope, required fields, stable ordering, bounds, consistency and whether entities must be tracked |
| Slow query | Actual SQL shape, round trips, returned rows/columns, existing indexes and a representative baseline |
| Write or race | Database-enforced invariant, expected competing writers, atomicity, conflict result and retry/idempotency policy |
| Separate read model | Authority, required freshness, transaction or delivery boundary, version/order handling, replay and read-your-write contract |
| Schema change | Current snapshot, deployed migration state, old/new application overlap, data volume, locks, backfill and recovery plan |
| Test | Behavior that needs the production provider, isolation/cleanup ownership, credentials and execution approval |

Explain material alternatives before implementing them. Prefer a normal scoped context for a
request-sized unit of work; use a factory for independently scoped operations or long-lived
services. Neither pooling, no-tracking, split queries nor compiled queries is a blanket upgrade.
Separate read projections from mutation logic where useful without requiring a mediator, separate
database or event sourcing. Load the read/write section of the queries reference before adding a
persisted projection or changing the consistency contract.

### 3. Implement Through the Existing Boundaries

1. Apply the relevant reference's procedure and the provider's current documentation. Keep domain
   policy in the owning application service; controllers, components and tooling should not grow
   a parallel database access path.
2. Wire registrations, runtime and design-time configuration consistently. Preserve provider
   conditions and existing schema names; a mapping refactor can be a destructive schema change.
3. When a model changes, scaffold a migration and inspect its SQL/data operations using the
   migration reference. Do not rewrite published migration history to conceal a model change.
4. Preserve cancellation, async disposal, tenant scope, exception translation, concurrency
   semantics and transaction ownership. Do not catch a database error and return empty data or
   success, and do not translate every `DbUpdateException` into a duplicate-record conflict.
5. Update affected tests and documentation in the same change. Record deferred work at the owning
   declaration or in a scoped issue, with the constraint and revisit trigger rather than a
   speculative persistence roadmap.

### 4. Verify the Exact Contract

With approval, select only the checks required by the change:

- Build affected solutions/configurations/retained TFMs, including published-package paths when
  local project substitutions differ.
- Check model/snapshot drift and inspect generated migrations and SQL before producing deployable
  artifacts. A migration file's presence does not establish model consistency or deployment safety.
  Update any test that pins the migration list; it often carries an integration trait that a
  credential-free local filter skips, so it first fails in CI.
- Test query translation, constraints, JSON/provider types, transactions and races against an
  isolated instance of the production database engine where those semantics matter. SQLite and
  EF InMemory are not PostgreSQL substitutes.
- Verify old and new application compatibility with the expanded schema, fresh initialization and
  upgrade of existing data. Schema rollback and application rollback are separate operations.
  Seed upgrade fixtures through the historical schema, not the newer entity model. Bootstrap
  operator-owned extensions only inside the isolated fixture database before real migrations.
- For performance changes, compare the claimed metric with representative data and equivalent
  conditions; verify result correctness as well as latency, allocations, query count or row volume.
- Exercise authorization, duplicate writes, stale revisions, cancellation and failure paths when
  touched. Prove all mutating paths maintain the same invariant, including bulk SQL.
- On provider upgrades, re-establish failure assertions on every retained target: the same server
  error may surface directly or through an execution-strategy wrapper. Require the exact expected
  exception envelope and SQLSTATE/provider code; do not accept arbitrary exceptions as an outage.
- For a persisted read model, verify transaction visibility or the explicit eventual-consistency
  contract, including duplicate/out-of-order delivery, recovery and tenant-scoped rebuilds.

Report concrete files/symbols, the invariant or query shape changed, validation performed and
remaining deployment/backfill/operator steps. Separate code verification from checks declined or
blocked by credentials/infrastructure. Never present an empty database, successful restore or
mocked provider test as proof of production correctness.
