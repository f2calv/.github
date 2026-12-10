# AppHost Validation and Reporting

Use this checklist to prove the affected lifecycle and surfaces, not just partial-file symmetry.

## Execution Boundaries

Ask before builds or tests. Start with static compilation/editor diagnostics and the smallest host
tests covering the change. When authorized, verify the actual process or test host starts for each
affected composition.

Build the complete Debug solution when it uses adjacent source references. Validate the Release
solution after the required package versions exist; never predict unpublished versions.

## Minimum Acceptance Cases

An AppHost refactor should normally prove:

1. Missing and invalid configuration fails safely; the default supported role starts and every
   additional supported role resolves its DI graph or finite operation completes as designed.
2. Empty, unknown and incompatible role selections fail according to the existing contract.
3. Command-line mode overrides have defined precedence and do not leak host-only arguments into
   ordinary configuration; each thin entry point passes the intended entry assembly for user
   secrets/configuration.
4. Disabled controllers, MCP tools, gRPC services and workers remain unavailable; worker-only roles
   expose only their intended operational surface. Finite modes start no unrelated services.
5. Authentication and authorization remain attached to the same surfaces; middleware and endpoint
   inventory match the prior contract.
6. Middleware order preserves exception handling, routing, authentication, authorization and request
   logging; the request summary stays outermost.
7. Liveness does not depend on failures it cannot repair; readiness reflects required dependencies.
8. Cancellation reaches workers/transports, shutdown remains bounded, and interactive consoles
   translate Ctrl+C into cooperative cancellation and dispose their host.
9. Shared prerequisites are registered once; no duplicate singleton, hosted service, database
   migration or event-stream owner appears. Every registered `IBgFeature` has exactly one
   supervisor in each supported composition.
10. Unexpected faults remain failures; fatal background faults survive graceful StopHost shutdown as
    a nonzero process result. Use the [process-level example](../examples/process-outcome.md#process-level-validation)
    rather than only asserting an in-memory exit-state value.
11. Post-start observer callbacks contain and log rejected updates without hiding startup failures.
12. Logging and telemetry initialize once and flush, and each event reaches each sink once.
13. Debug and Release dependency paths remain semantically equivalent; Debug-only host modes fail
    clearly in Release rather than silently changing behavior.

## Reporting

Report:

- entry points and supported host modes;
- lifecycle before and after;
- intentional differences retained;
- files and contracts changed;
- shared primitives reused or deliberately not extracted;
- validation run and not run;
- remaining operational risks.

Distinguish source evidence from observed execution. Do not commit, push, publish or deploy unless
separately authorized.
