# Process Outcome Example

Use one process outcome shared by the AppHost and background supervisor. This orchestration
fragment assumes configuration, effective role selection, logging, feature/transport registration
and supervision have completed according to the [lifecycle contract](../references/lifecycle-and-outcomes.md).
The helper APIs below are supplied, for example, by the public `CasCap.Common` libraries; an
application may use equivalent shared primitives.

## Retained Process State

```csharp
try
{
    await using var app = builder.Build();
    var exitState = app.Services.GetApplicationExitState();
    await app.RunAsync();
    return exitState.ExitCode;
}
catch (Exception exception)
    when (exception is not OperationCanceledException and not TaskCanceledException
        and not HostAbortedException)
{
    Log.Fatal(exception, "{AppName} terminated unexpectedly",
        AppDomain.CurrentDomain.FriendlyName);
    return 1;
}
finally
{
    await Log.CloseAndFlushAsync();
}
```

Normal graceful RunAsync completion returns the retained exit state. Startup, direct-operation and
fatal supervised background failures produce one; cleanup runs before the process exits.
Cancellation exceptions excluded by this catch propagate: this is not a blanket conversion of
startup or unexpected cancellation into zero. Apply the application's explicit owned-cancellation
policy and test it separately.

Exclude `HostAbortedException`: `WebApplicationFactory` throws it at `Build()` to take over the entry
point. A handler that catches it returns 1 instead, and every in-process test host then fails with
"The entry point exited without ever building an IHost".

A startup guard that throws before `Build()` no longer reaches `WebApplicationFactory`; it becomes
a fatal log entry and exit code 1. Test those guards by calling the entry point's `RunAsync`
directly, asserting the exit code and the captured fatal event. Run them in a collection with
parallelization disabled, because they replace the static Serilog logger and process environment.
Test start-time options validation through the registered `IValidateOptions<T>` services instead.

Resolve `ApplicationExitState` before `RunAsync`: host execution can dispose the service provider
before returning. The feature supervisor marks the retained state before requesting
`StopApplication` and rethrowing. .NET logs the unhandled `BackgroundService` exception and performs
normal host shutdown; the AppHost reads the retained failure result afterward.

Background services outside that supervisor must either use an equivalent owning supervisor or mark
the same state before requesting shutdown. `BackgroundServiceExceptionBehavior.StopHost` alone does
not record a process failure.

Do not use `Environment.Exit(1)` for ordinary host failures: it bypasses normal shutdown, disposal
and logging/telemetry flush. Do not rely on `StopApplication` or
`BackgroundServiceExceptionBehavior.StopHost` alone, because graceful host completion does not
establish a nonzero process result.

For finite modes such as `--migrate`, return zero only after the operation and cleanup complete.
Catch and log unexpected failures at the same process boundary and return one.

## Process-Level Validation

Build a credential-free fixture executable with synthetic modes, then launch its built DLL through
`dotnet` from the test process. Assert the real child `ExitCode`, not only the in-process state:

| Fixture mode | Expected |
| --- | ---: |
| Fatal supervised daemon feature | `1` |
| Requested graceful shutdown | `0` |
| Finite migration success | `0` |
| Finite migration failure | `1` |

Redirect stdout/stderr, use a bounded timeout, and kill only the owned child process tree after a
test timeout. The fixture must not load credentials, contact services or apply a real migration.
