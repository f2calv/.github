# Test Authoring Details

Read for test-project layout, host/component fixture failures or a test-project README.
The [testing instructions](../../../instructions/dotnet.testing.instructions.md) own classification,
approval, credentials, diagnostics, assertions and duplication invariants; the
[command reference](command-syntax.md) owns runner selection and execution syntax.

## Layout

Organise each `*.Tests` project by test type:

```text
Tests/
├── Unit/           # Self-contained: no DI container or external services
└── Integration/    # Requires DI, configuration or an external service
    └── TestBase.cs # Shared integration-test setup
```

## Fixture Failures

- Assert the actual startup failure, not a disposal wrapper: when `WebApplicationFactory` masks a
  fast startup exception, exercise it with `Host.StartAsync` and cover HTTP behaviour separately.
- In bUnit, prove component cleanup with `DisposeComponentsAsync`, not by disposing the wrapper.

## Test Project README

Every `*.Tests` project README must include:

- A tests table with method count and expanded test-case count; a `[Theory]` expands to multiple cases.
- Every trait category used in the project.
- A skipped-tests section listing each skip reason and count.
- A diagram of the `Tests/` folder layout.
