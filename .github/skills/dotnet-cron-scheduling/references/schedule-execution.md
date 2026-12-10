# Schedule Execution and Verification

Use this procedure for parser validation, sequential runners, startup/manual/distributed composition
and deterministic timing checks after defining the [schedule contract](../SKILL.md#schedule-contract).

## Workflow

### 2. Parse and Validate Once

With Cronos, the standard five fields are:

```text
minute hour day-of-month month day-of-week
0      *    *            *     *              hourly at minute zero
*/15   *    *            *     *              every fifteen minutes
```

Use `CronExpression.Parse(expression)` for the standard format. A six-field expression requires
explicit `CronFormat.IncludeSeconds`; never guess the dialect from a field count.
Validate configured expressions at startup with the same parser/format used at runtime.
Define behavior when an expression has no future occurrence. For a required recurring worker,
reject syntactically valid but impossible calendars at startup rather than silently leaving its
schedule inactive.

Do not assume Unix, Quartz, cloud scheduler and Cronos expressions are interchangeable.
Verify day-of-week numbering, simultaneous day-of-month/day-of-week constraints and supported
operators against the selected parser. Never import another dialect's year field or special
characters without verification.

Use offset-aware timestamps and select occurrences in UTC unless business requirements demand
another zone. For local schedules, verify skipped and repeated DST times using the actual parser;
do not emulate zones by adding a fixed offset.

### 3. Reuse Sequential Timing Mechanics

Reuse a shared schedule runner where one exists. For example, the public `CasCap.Common.Services`
library exposes `CasCap.Common.Services.CoalescingScheduleRunner`:

- `RunAsync(cron, timeProvider, callback, cancellationToken)` selects UTC occurrences strictly
  after its cursor, awaits each callback and coalesces missed occurrences after completion.
- `GetNextOccurrence(cron, cursor)` performs the same exclusive UTC selection.
- `RunWithTimeoutAsync(operation, timeout, timeProvider, cancellationToken)` cancels a cooperative
  operation on deadline and awaits it before returning or reporting timeout.

Verify these APIs in the consumer's actual project/package graph. Checkout availability does not
prove that a published package contains them; preserve conditional Debug source references and
report any publication prerequisite.

Keep the reusable runner free of application jobs, storage clients, UI state, deployment coordinates
and Redis ownership. Avoid extracting a broad scheduler framework for one callback.
When moving an existing runner, migrate its real consumers and regression coverage together;
do not leave a second copy or compatibility wrapper.

Use injected `TimeProvider` for occurrence selection, delays and deadlines. Bound long delays to
the platform timer's supported range, re-check wall-clock time after waking, and check cancellation
before invoking the callback. A callback fault must remain observable.

### 4. Compose Startup, Manual and Distributed Execution

Start leader-only schedules inside the ownership callback, never before acquisition.
An immediate startup run should also be inside that boundary; a standby becoming leader must
perform the required recovery run. Cancellation must stop and await all schedules before release.

For several long-lived schedules, use the existing supervised lifecycle rather than detached tasks
or CPU-limited scheduling that can starve some loops. Keep one schedule's cursor independent of
the others. Follow the leadership skill for child-fault supervision and lease-loss handling.

An administrator request may reach a standby replica. If it must survive disconnects/restarts,
persist an authorized request and let the owner claim it; a process-local signal is insufficient.
Coalesce repeated requests when the domain permits it, and serialize manual and scheduled
execution through the same authoritative claim path. Return durable acceptance separately from
successful completion.

For reconciliation, compare authoritative source state with durable work/results, not transient
queue contents. Only a complete successful inventory plus source revalidation can authorize
absence-based cleanup. Partial listings, permission failures and network errors are not deletions.
Fence cleanup against active writers so stale processing cannot republish removed results.

Scheduling must not reset attempt limits, replay uncertain external submissions, enable paid
processing or regenerate unchanged results implicitly. Those are application-owned decisions.

### 5. Verify the Real Timing Contract

With approval, use fake clocks and explicit completion/timer-registration gates. Avoid fixed sleeps
and arbitrary `Task.Yield` counts as evidence that the next timer exists.

Cover:

- Five-field parsing, rejected invalid dialects and startup validation.
- Exclusive cursors at an exact boundary, nonzero offsets and any configured DST behavior.
- Startup execution, next regular occurrence and reacquisition.
- Slow callbacks spanning several occurrences: no overlap and the chosen coalescing/catch-up rule.
- Independent schedules, manual/scheduled contention and repeat-safe durable request handling.
- Cancellation during a delay/callback, callback faults and awaited timeout cleanup.
- Cancellation-ignoring callbacks: the wrapper must not abandon work or report clean completion.
- Restart, expired claims and stale-owner writes where durable/distributed execution is involved.

Build every retained target framework when extracting into a multi-targeted library and validate
the actual consumer. Distinguish fake-clock timing tests, database race tests and observed live
failover; none substitutes for the others.

Report the expression/dialect, zone, startup and missed-run policies, overlap boundary,
ownership/fencing, deadline behavior, executed checks and deployment/publication prerequisites.
