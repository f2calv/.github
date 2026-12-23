# Level Policy

Apply this event budget per workload. Record a deliberate exception beside the logging call.
Map the intent to the actual runtime levels using the selected runtime reference.

## Level Contract

| Intent | Who acts | Volume rule | Examples |
| --- | --- | --- | --- |
| Critical | On-call, immediately | Once, then the process exits or stops serving | Unrecoverable startup dependency, corrupted state |
| Error | Someone, soon | Once per failed unit of work or failed request | Unhandled exception, 5xx, dead-lettered message, failed job |
| Warning | Someone, if it persists | Once per transition into a degraded state | Dependency unavailable with retry, slow request, failed health probe |
| Information | Nobody; it is the audit trail | Scales with work and state changes, not elapsed time | Startup, configuration activation, leadership transitions, request or batch summary, recovery |
| Debug | A developer diagnosing | May scale with items, polls and loops | Per-item progress, successful poll, cache hit or miss, repeated failure |
| Trace or verbose | A developer, locally | Unbounded; never enabled in a deployed environment by default | Protocol internals, suppressed health and static-file summaries |

At information level, an idle replica writes nothing after startup except deliberate periodic
summaries no more often than every few minutes; a busy replica writes about one line per request
or unit of work. Libraries or frameworks may lack a critical or trace level: do not claim a native
equivalent without checking its actual filters and exported severity.

## Workload Budgets

| Workload | Information | Debug |
| --- | --- | --- |
| Web API | Startup, one summary per non-trivial request, state changes and shutdown | Service detail, cache results, skipped work |
| Worker or daemon | Start and stop, transitions, one summary per batch or cycle that did work, recovery | Each poll, empty cycle, standby loop, per-item progress |
| Message consumer | Started, stopped, rebalanced, periodic throughput summary | Each message handled and acknowledgement |
| Finite job or CLI | Start with safe parameter shape, completion counts and duration, process result | Per-item progress, page fetches |
| Interactive console | Little or none while the UI renders; route diagnostics elsewhere or raise the console threshold | Underlying workload detail |

Startup summaries name version, enabled roles and environment, never configuration values,
endpoints or identities. Use metrics for rates and latencies. Batch work emits counts and duration;
empty cycles do not emit information. A long job may report progress at bounded intervals.

## Failure Transitions

For a retrying dependency, log one warning on transition into failure, repeat details at debug,
and log one information event on recovery with failure count and duration. Escalate once to error
when a deadline or retry budget is exhausted. Keep state scoped to the actual operation and
supervise concurrent access. The [.NET example](dotnet.md#failure-transition-example) demonstrates
the pattern; use the native clock and synchronization primitives in other runtimes.

## HTTP Summary Levels

Classify in order: client cancellation at debug; an unhandled exception at error; a health probe
at trace/verbose on success or warning on failure, including a 5xx; other 5xx at error; an unmatched
404 at debug; successful static files at trace/verbose; a slow non-streaming request at warning;
and other responses at information. Where a runtime lacks trace/verbose, suppress successful
probes and static files by an explicit filter by default rather than inventing a severity.
Streaming and protocol upgrades need separate duration semantics. The exception handler emits its
exception event once; the summary carries no stack.

## Common Noise and Gaps

- Multiple framework request lines plus an application summary: retain one summary.
- Warning on each failed poll or retry: log transitions and recovery, not steady state.
- An exception logged by multiple layers: log at the handling boundary, translate without logging.
- Missing optional configuration reported for every use: warn once per setting, then debug.
- Too little output after lowering a threshold: check whether events exist, all filters and delivery.
- Raw paths, queries, claims, payloads or identifiers in automatic context: remove them at source
  or before export; follow the shared operator-diagnostics rule for exceptional diagnostics.
- A heartbeat every few seconds: use a bounded summary in minutes or only when work happened.
- Duplicate provider forwarding: select one pipeline owner and test every destination.
