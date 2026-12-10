# Lifecycle and Outcomes

Use this reference to trace bootstrap ordering, configuration snapshots, shutdown ownership and
the process result.

## Execution Order

Trace executed code in order, preserving real dependency stages rather than imposing a cosmetic
sequence on different applications:

1. Bootstrap diagnostics and parse special modes; remove or normalize host-only arguments before
   ordinary configuration binding.
2. Create the builder; establish configuration providers and secret-store augmentation before
   binding root options and startup snapshots.
3. Initialize application logging, infrastructure/dependencies and observability.
4. Apply mode overrides before effective feature/role validation; register features and HTTP/
   protocol services in dependency order.
5. Complete all background registrations, including protocol companions, before one supervisor.
   Configure host options and shutdown.
6. Build; apply middleware starting with the request summary before exception handling; map the
   selected endpoints.
7. Run the daemon or finite operation; trace cancellation, failure, disposal, logging flush and
   process result.

Record where each step lives and the state it passes to later phases. Finite modes take their own
minimal branch; [host modes](./host-modes.md) owns that contract.

When extending a preconfigured host with local JSON, insert the local tier before its existing
higher-priority providers. Reuse a shared helper rather than clearing the framework pipeline,
blindly appending JSON after it, or duplicating its User Secrets, environment and command-line
providers. Verify the actual default host with synthetic files and override values.

## Shutdown Policy Parity

Compare explicit shutdown timeouts and draining behavior across otherwise similar long-running
hosts. A missing timeout is an audit question, not automatically a defect: confirm configuration,
worker drain needs, orchestrator grace period and existing defaults before aligning it.

For example, hosts built on the public `CasCap.Common` libraries set
`CasCap:HostLifecycleConfig:ShutdownTimeoutMs` through `AddApplicationHostLifecycle`. Keep
Kubernetes `terminationGracePeriodSeconds` longer than the host timeout, including any `PreStop`
duration and a safety margin. Finite Jobs do not use the daemon shutdown budget; bound them through
Job deadlines and retry policy.

## Failure and Process Results

Trace effective process behavior rather than trusting a declared `Task<int>`. A host that wraps and
rethrows an unexpected exception does not return its trailing success value. Tests should assert the
actual process or entry-point outcome for success, cancellation, expected finite completion and
unexpected failure.

For Kubernetes daemons, distinguish top-level and background failures:

- the AppHost logs unexpected startup/direct failures once and returns one;
- requested shutdown or normal cancellation returns zero;
- background supervision marks a shared failure outcome before requesting `StopApplication`;
- the AppHost returns that outcome after `RunAsync` completes and cleanup finishes.

Inventory direct `AddHostedService` registrations separately. A service outside the shared
supervisor must mark the process outcome itself or use another owner that does; `StopHost` alone can
still produce a successful AppHost result. Use [background ownership](./feature-and-transport-composition.md#background-ownership)
to distinguish supervised workers, startup initializers and non-fatal observers.

Exact nonzero values are rarely useful for daemons; use one unless an external process contract
requires more. Jobs depend on zero versus nonzero for completion and retry behavior.

The [process outcome example](../examples/process-outcome.md) shows retained exit state, test-host
abortion, disposal and finite-mode failure handling. Its cancellation exclusions propagate an
exception; they do not themselves convert it to successful cancellation.
