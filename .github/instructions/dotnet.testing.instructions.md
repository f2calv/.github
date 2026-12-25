---
description: 'C# test structure, credentials, diagnostics, naming, assertions, duplication and README conventions for xUnit v3 on Microsoft.Testing.Platform.'
applyTo: '**/*Tests/**/*.cs,**/*Tests/**/README.md,**/*Tests*.csproj'
---

# C# Testing

## Test Platform

- Tests run on `Microsoft.Testing.Platform` with xUnit v3 only — no VSTest packages, properties or
  command lines. Use the `dotnet-test-platform` skill for project setup, migration, `dotnet test`
  syntax, filters, coverage and CI steps.
- **Do not run tests without explicit user approval.**

## Folder Structure

Keep `Tests/Unit/` and `Tests/Integration/` primary; add subfolders only for distinct categories.
The [test authoring reference](../skills/dotnet-test-platform/references/test-authoring.md)
owns the layout diagram, fixture-failure procedures and test-project README checklist.

## Unit Tests

- Self-contained tests belong in `Tests/Unit/`: no DI container, integration `TestBase`, credentials
  or network access. Prefer captured offline payloads to live calls.
- Use domain traits such as `Parsing`, `Serialization` or `Generation`, not `Unit`.
- May take `ITestOutputHelper` directly.

## Integration Tests

- Mark integration tests with `[Trait("Category", "Integration")]` once per homogeneous class,
  or per method in mixed classes. Use traits for selection, `Tests/Integration/` for navigation,
  and `TestBase` only for shared setup.
- Add `[Trait("Category", "Live")]` to tests that use real accounts, hardware, deployed services,
  or private retained data. Require explicit opt-in before clients, private reads or side effects.
  Default CI excludes `Category=Live`; provision or explicitly exclude other unavailable dependencies.
- Skip when credentials are absent. CI reads them only from secret-backed environment variables.
  Never commit or log credentials, account identifiers or resolved secrets, including in appsettings.
- Shared remote tests stay read-only; registration and interactive authentication stay outside the run.
- The `dotnet-test-platform` skill's
  [integration test setup](../skills/dotnet-test-platform/references/integration-test-setup.md)
  covers `TestBase` wiring, the configuration chain, test environment naming and disposal.

## Fixtures and Disposal

- Dispose every `ServiceProvider` a test builds; make stateless helpers `static`; avoid shared
  mutable static state so each test is independently repeatable.

## Diagnostic Output

- Write diagnostics through `ITestOutputHelper` or an `ILogger` routed to it. Never use
  `Debug.WriteLine` or `Console.WriteLine`, which the runner does not capture, and never call
  `Debugger.Break()`, which hangs CI.
- Emit only failure-relevant values, decisive ones in assertions; prefer interpolation to
  concatenation or composite formatting.

## Structure and Duplication

- Consolidate tests that differ only by input into a `[Theory]` with `[InlineData]`; keep `[Fact]`
  where setup or assertions do not parameterise cleanly.
- For fixture/assertion-only variation, extract a private assertion-named helper. Extract repeated
  arrange blocks by their third use, or second if longer than a few lines.
- Derive fixture variants from a shared private builder in the same `*TestData.cs`.
- Name tests after the method/feature (`UploadDocument`), underscore-separated phases for lifecycles
  (`ItemLifecycle_CreateGetUpdateDelete`), never BDD sentences (`Should_Return_Column_When_Given_Valid_Input`).

## Assertions

- Assert meaningfully with the most specific assertion (`Assert.Equal`, `Assert.Single`,
  `Assert.Throws`), never placeholders such as `Assert.True(true)`.
- Assert nullable chains one level at a time (`Assert.NotNull(x); Assert.NotNull(x.Y);`), never
  `Assert.NotNull(x?.Y)`: SonarQube S2259 then reports `x` as possibly null and fails the gate.
- Never swallow an exception from the system under test in a `try`/`catch`.
- Delete timing-only tests that assert nothing; move wanted measurements to BenchmarkDotNet.
- A reported-issue fix adds a previously failing test, names the issue in a comment and uses offline
  captured input, not a live service.

## Dead Code and Shared Data

- Delete commented-out, unreachable and permanently skipped tests with their unused helpers, fields
  and usings in the same commit.
- Keep shared generators and fixtures in `*TestData.cs` at the `Tests/` root, regression reference
  data in `*Patterns.cs`, and object builders in `static` helper classes. When splitting suites, move
  shared fakes into a support library or linked source; never reference another test executable.
