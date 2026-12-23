# Rust Logging

Apply the shared event policy with `tracing` and the
[Rust instructions](../../../instructions/rust.instructions.md). Inspect the application's actual
subscriber layers and web framework rather than assuming a particular exporter or middleware.

- Install one subscriber from the application entry point. Trace `EnvFilter`, per-layer filters,
  formatting layers and OpenTelemetry forwarding: enabled events can still be filtered by a layer,
  and multiple formatting layers can duplicate output. Verify the actual composed subscriber.
- Use constant messages and safe structured fields. `#[instrument]` records arguments by default:
  use `skip` or `skip_all` for credentials, payloads and identifiers, then add only approved fields.
  Review span fields as well as events, `ret`/`err` instrumentation and error `Display` or
  `Debug` output.
- Map information, warning, error, debug and trace to `INFO`, `WARN`, `ERROR`, `DEBUG` and
  `TRACE`. `tracing` has no built-in critical level: use `ERROR` and preserve critical intent
  through an explicitly designed, tested export mapping if a collector requires it.
- Put correlation on a request or work span without recording raw URLs, request bodies or user
  identifiers. Use instrumented futures or framework span propagation; do not hold a
  `Span::enter` guard across an `.await`, which can attribute unrelated work to the span.
- Wrap the request lifecycle using the framework's matched route template, not the raw URI.
  Verify response completion, exception/error ownership, cancellation and long-lived streams.
  With non-blocking writers, retain the guard for the host lifetime and explicitly account for
  queue saturation, lost events and flush on shutdown.
- With isolated subscribers and captured output, test actual layer filters, propagation, span
  fields, duplicates and privacy, including automatically recorded fields. Confirm exporters
  preserve the intended level and event fields rather than assuming formatter output does.

Use the existing `RUST_LOG` convention and check effective per-target filtering. Reloading a filter
does not by itself provide the shared authorization, expiry and baseline-restoration contract.
See the [`instrument` reference](https://docs.rs/tracing/latest/tracing/attr.instrument.html) and
[span async guidance](https://docs.rs/tracing/latest/tracing/struct.Span.html#in-asynchronous-code).

For example, the shared batch-summary contract can carry a safe count as a structured field:

```rust
fn report_batch(count: usize) {
    tracing::info!(count, "processed batch");
}
```
