# .NET Logging

Apply the shared logging policy with `ILogger`, the host's configured providers and Serilog where
used. Follow the [C# instructions](../../../instructions/dotnet.csharp.instructions.md) for
message templates, scopes, source-generated logging and guards, and the
[configuration instructions](../../../instructions/dotnet.configuration.instructions.md) for
startup snapshots and secrets.

## Pipeline and Request Summary

Trace bootstrap and host logger ownership, including Serilog `writeToProviders` versus Serilog as a
Microsoft logging provider; enrichers, scopes, sinks, category overrides and sink thresholds; and
OpenTelemetry forwarding after any provider clearing. A sink threshold can only drop events.
Choose one console writer and test each forwarded provider.

Register request-summary middleware first, before exception handling, so it times authentication,
authorization and the full pipeline. Keep framework hosting and routing request lines at warning
when an application summary is present. Avoid `AddHttpLogging`, `UseW3CLogging` and custom body,
header or cookie capture by default. ASP.NET Core hosting scopes may attach the raw `RequestPath`
to every event; remove it from the exported pipeline. Check exception-handler diagnostics
suppression on the target framework so the exception event is neither lost nor duplicated.
Use safe request and trace identifiers for correlation; do not attach raw paths or query strings.

The public [CasCap.Common.Hosting.AspNetCore example](https://github.com/f2calv/CasCap.Common/tree/main/src/CasCap.Common.Hosting.AspNetCore)
implements `UseCasCapRequestLogging` and `AddCasCapDefaults`; reuse an existing shared helper when
it fits rather than copying middleware. Successful health and static-file requests use Serilog
`Verbose`, below `Debug`. Preserve the existing request classifications, including unmatched 404,
client cancellation and long-lived streaming.

## Levels and Configuration

The usual deployed pipeline minimum is `Information`, with framework categories at `Warning`.
Category overrides are independent of the minimum; sink thresholds can only filter further.
Changing the minimum does not reveal events filtered by an override or create events not emitted.
Use code defaults and configure only deliberate deviations; development may lower application
categories to `Debug`. Baseline categories, sinks and formats are restart-only unless separately
designed. A runtime level switch must satisfy the shared authorized, expiring-switch contract.

Use `ILogger<T>` templates and source-generated `[LoggerMessage]` methods as the C# instructions
require. Compare cross-language behavior before extracting a helper; an extension method needs a
real reusable receiver contract, not just Python or Rust syntax translated to C#.
The [.NET high-performance logging guidance](https://learn.microsoft.com/en-us/dotnet/core/extensions/logging/high-performance-logging)
explains when source generation avoids runtime template parsing and boxing.

## Failure Transition Example

```csharp
public sealed partial class InventoryPollBgService(ILogger<InventoryPollBgService> logger, TimeProvider timeProvider) : BackgroundService
{
    private int _consecutiveFailures;
    private DateTimeOffset _failingSince;

    private void OnPollFailed(Exception exception)
    {
        if (_consecutiveFailures++ == 0)
        {
            _failingSince = timeProvider.GetUtcNow();
            LogPollFailing(logger, nameof(InventoryPollBgService), exception);
        }
        else
            LogPollStillFailing(logger, nameof(InventoryPollBgService), _consecutiveFailures);
    }

    private void OnPollSucceeded()
    {
        if (_consecutiveFailures == 0)
            return;
        var downtime = timeProvider.GetUtcNow() - _failingSince;
        LogPollRecovered(logger, nameof(InventoryPollBgService), _consecutiveFailures, downtime);
        _consecutiveFailures = 0;
    }

    [LoggerMessage(Level = LogLevel.Warning, Message = "{ClassName} inventory poll failing, retrying")]
    private static partial void LogPollFailing(ILogger logger, string className, Exception exception);

    [LoggerMessage(Level = LogLevel.Debug, Message = "{ClassName} inventory poll still failing ConsecutiveFailures={ConsecutiveFailures}")]
    private static partial void LogPollStillFailing(ILogger logger, string className, int consecutiveFailures);

    [LoggerMessage(Level = LogLevel.Information, Message = "{ClassName} inventory poll recovered ConsecutiveFailures={ConsecutiveFailures} Downtime={Downtime}")]
    private static partial void LogPollRecovered(ILogger logger, string className, int consecutiveFailures, TimeSpan downtime);
}
```

The worker calls these handlers around each poll; its execution method is omitted. Compute downtime
before the logging call, and synchronize state if calls can overlap.
