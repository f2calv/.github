---
name: dotnet-redis
description: 'Design, implement, audit or troubleshoot Redis data access in .NET services: key roles (cache, state, stream, lock), cache-aside through a shared caching library such as CasCap.Common.Caching, absolute versus sliding expiration, TTL jitter, invalidation, cache stampedes, hashes, sorted-set series, streams and consumer groups, keyspace notifications, eviction policy and Sentinel endpoint placement. Use when adding a cached read, choosing a Redis data type, setting an expiration, placing keys on an endpoint, or diagnosing stale, missing, evicted or duplicated Redis data.'
argument-hint: 'mode={design|apply|audit|diagnose} [scope=feature|application|workspace]'
---

# Redis Data Access

Redis is a fast shared layer in front of an authoritative store, and a home for data whose loss is
acceptable or recoverable: derived snapshots, time series, event streams and coordination leases.
Decide that role for every key before choosing a data type, an expiry or an endpoint.

| Concern | Authority |
| --- | --- |
| Key names, type segments, consumer-group names, stats and lock key formats | [Redis instructions](../../instructions/dotnet.redis.instructions.md) |
| Redlock leader election, lease lifecycle and failover behaviour | [`dotnet-leadership-election` skill](../dotnet-leadership-election/SKILL.md) |
| Options types, validation and appsettings layering | [Configuration instructions](../../instructions/dotnet.configuration.instructions.md) |
| Key roles, cache patterns, expiry, invalidation, streams, endpoint placement and validation | This skill |

Do not restate rules from those files here; link to them.

## Modes and Boundaries

| Mode | Outcome |
| --- | --- |
| `design` | Classify the data, choose the type, expiry, invalidation and endpoint, and record the decision. No edits. |
| `apply` | Implement the agreed design, wire configuration, update documentation and add deterministic tests. |
| `audit` | Inventory Redis access and uncached repeated reads, and report role, expiry, invalidation and placement gaps without edits. |
| `diagnose` | Trace one symptom (stale, missing, evicted or duplicated data) to its cause. |

- Never write, delete, flush, expire or rename live Redis keys, create or destroy consumer groups, or
  change server configuration without explicit authorization. Diagnose with read-only commands.
- Ask before running tests, including Redis-backed integration tests.
- Keep real hostnames, addresses, database numbers and private key layouts out of public files. Use
  synthetic domains such as `catalog` or `orders` in examples.
- In an audit, confirm every finding against the code before reporting it. Pattern searches
  routinely misreport immutable versioned keys as stale, miss a TTL set on a separate line, and
  treat consumer names built from the pod hostname as shared across replicas.

## Workflow

1. **Classify before designing.** Apply the
   [role inventory](references/key-design-and-diagnostics.md#1-classify-every-key-by-role) and
   [data-type selection](references/key-design-and-diagnostics.md#2-choose-the-data-type) to each
   affected key, its authority and its access bounds.
2. **Use the existing cache boundary.** Follow the
   [shared-library and uncached-read audit procedure](references/key-design-and-diagnostics.md#3-cache-reads-through-the-shared-library).
   Use the [cached read example](examples/cached-read.md) for the read/write shape and
   [cache patterns](references/cache-patterns.md) before choosing a non-cache-aside design.
3. **Choose expiry from the role and consistency contract.** Apply
   [expiry rules](references/key-design-and-diagnostics.md#4-set-expiry-deliberately), including
   local/remote alignment, partition retention and stream/lock distinctions.
4. **Design stream delivery explicitly.** Follow
   [stream production and consumption](references/key-design-and-diagnostics.md#5-produce-and-consume-streams)
   before adding groups, acknowledgements or replay.
5. **Validate endpoint suitability.** Apply
   [key placement](references/key-design-and-diagnostics.md#6-place-keys-on-an-endpoint) and load
   [topology](references/topology.md) before endpoint, Sentinel, eviction or role-migration changes.
6. **Prove the affected behavior, or trace one symptom.** Use the
   [validation matrix](references/key-design-and-diagnostics.md#7-validate) with approved isolated
   fixtures. In diagnose mode, follow the
   [ordered read-only checks](references/key-design-and-diagnostics.md#diagnose), including effective
   endpoint verification and potentially mutating read helpers.

## Maintaining This Skill

- Recheck section 3 of the key-design reference when `IDistributedCache`, `DistributedCacheService`
  or the Redlock cache-miss timings change, and keep the example compiling against the current API.
- Replace the single-connection note in section 6 of that reference once named connections and
  Sentinel support ship in `CasCap.Common.Caching`, and update the topology reference to match.
- Fold newly verified patterns, such as refresh-ahead or tag invalidation added to the library, into
  the cache patterns reference rather than this file.
- Add each newly diagnosed failure mode to the reference's Diagnose section with the command that
  exposed it.
- Recheck StackExchange.Redis and Redis server behaviour (Sentinel, field-level hash expiry, stream
  trimming) when their major versions change.
