---
name: dotnet-exceptions
description: 'Audit and refactor C#/.NET exception throwing: replace raw or misused exception types, introduce area-specific subclasses of the shared domain exception base for recurring failures, and keep messages free of secrets. Use when reviewing throw sites, consolidating domain-exception usage, or adding a new failure area.'
argument-hint: 'mode={audit|apply} [scope=repository|project|area]'
---

# .NET Exceptions

The shared C# instructions own the always-on rules: which type to throw, catch only to handle,
translate or enrich, and one exception per file under `Exceptions/`. This skill is the procedure for
auditing an existing codebase against them and introducing area exception types.

The *domain exception base* is the solution's shared base type for domain and runtime failures, for
example `GenericException` in `CasCap.Common.Exceptions`. Its sibling `ConfigurationException`, in
the same package and namespace, covers imperative configuration checks. Substitute the solution's
own types below.

## Modes

| Mode | Outcome |
| --- | --- |
| `audit` | No edits. Report throw-site counts by type and area, misused types and candidate area exceptions. |
| `apply` | Implement the approved candidates, update callers and tests, and validate. |

## Audit

Follow the [throw-site inventory and classification procedure](references/audit-and-classification.md#audit): distinguish arguments, object state, persisted data, configuration and real domain failures. Read messages and consumers, not filenames alone. Report candidates with evidence and obtain approval before API additions; coordinate unpublished shared types with the release train.

## Apply

Use the [classification and translation example](./examples/classification-and-translation.md)
to distinguish BCL/protocol failures from a justified area exception and its narrow caller catch.
The template uses an existing shared base; do not add a dependency merely to reproduce it.

1. Reuse an existing area type before creating one. Check the repository's `Exceptions/` folders
   first; for example, an area base such as `PaymentException` may already have a fitting
   `PaymentConfigurationException`.
2. Place each new type in the lowest project that owns the failure area, under `Exceptions/`, with a
   namespace ending in `.Exceptions`.
3. Shape:
   - Derive from the domain exception base, or from an area base when the area has several distinct
     failures. Make the area base non-sealed and every leaf `sealed`.
   - Provide the parameterless, message, and message-plus-inner constructors, or a primary
     constructor that carries structured properties (identifiers, ordinals, counts) a caller can
     inspect without parsing the message.
   - Document the type with one `<summary>` line saying when it is thrown.
4. Replace the throw sites. Keep each message, keep any `InnerException`, and remove credentials,
   tokens, connection strings, full local paths and personal data from messages while editing,
   including a request URL whose query string already carries an API key.
5. Before re-typing a site, find every consumer that classifies exceptions by type, such as a fault
   classifier, retry policy or health check, and confirm the new type lands in the same bucket.
   `InvalidDataException` derives from `IOException`, so a classifier that retries I/O failures
   would retry it; keep the old type where re-typing would change retry or recovery behaviour.
6. Update `catch` blocks, catch filters that match message text, and tests that matched the old
   type or message; `Assert.Throws` checks the exact type, so moving a site to a subtype still
   breaks its tests. Never widen a catch to `Exception` to absorb the change.
7. For a published package, record the new public types in the pull-request description and leave
   consumers on their pinned version until the release train reaches them.
8. Build in Release so that analyzers and multi-targeted frameworks compile; for a consumer adopting
   an unpublished shared type, build the Debug solution instead. Ask before running tests.

## Boundaries

- Do not add a shared-library reference to a contracts or client package only to reach the domain
  exception base; derive from `Exception` there.
- Do not convert BCL argument, state or protocol exceptions into area types, and never convert a
  requested `OperationCanceledException`.
- Keep this refactor separate from behaviour changes so that review can confirm only the thrown type
  changed.
- A validator shared between method arguments and persisted data keeps its area type rather than
  `ArgumentException`, because the same failure also reports bad stored data.

## Reference Area Types

Use the [area-type decision table](references/audit-and-classification.md#reference-area-types) to distinguish justified shared, area and protocol exceptions from unnecessary types.

## Maintaining This Skill

- Add each newly found misclassification pattern to the audit's list of misclassified sites.
- Refresh the audit command when repository layouts or test-project naming change.
- Record area types that proved useful, or unnecessary, in the
  [reference decision table](references/audit-and-classification.md#reference-area-types).
- Compile the example against the real domain base when its contract changes; retain explicit
  checks for inner exceptions, unrelated I/O failures and cancellation propagation.
