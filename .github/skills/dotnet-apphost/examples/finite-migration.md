# Finite Migration Example

Use these application-local fragments with the [host-mode contract](../references/host-modes.md#finite-migration-or-administrative-mode).
They illustrate composition, not a standalone executable or persistence implementation.
`FeatureConfig`, `FeatureNames` and `ApplicationDatabaseMigrator` stand for the application's existing
typed roles and migrator; retain their actual identifiers and validation rules.

## Effective Selection

In the migration partial, apply the mode override to a copy before parsing/validating roles:

```csharp
private const string MigrateArgument = "--migrate";

private static (string[] ConfigurationArgs, bool MigrateArgument) ParseMigrationMode(string[] args)
{
    var migrateArgument = args.Contains(MigrateArgument, StringComparer.Ordinal);
    var configurationArgs = args.Where(argument => argument != MigrateArgument).ToArray();
    return (configurationArgs, migrateArgument);
}

private static HashSet<string> ApplyMigrationOverride(
    FeatureConfig configuredFeatures,
    bool migrateArgument
)
{
    var selected = migrateArgument
        ? configuredFeatures with { EnabledFeatures = FeatureNames.DbMigrator }
        : configuredFeatures;
    return selected.GetEnabledFeatures();
}
```

Bind the required configuration section without eager daemon-role validation before calling this
helper. Normal selection still validates; the override must not mutate configured options. Use the
application's established missing-section and default-selection behavior.

## Owned Execution

The same partial owns `AddDatabaseMigration(builder)`: reuse the general data-layer prerequisite
registration and register the scoped migrator plus its options there. Its execution helper owns
the async scope:

```csharp
private static async Task RunDatabaseMigrationAsync(
    IServiceProvider services,
    CancellationToken cancellationToken
)
{
    await using var scope = services.CreateAsyncScope();
    await scope.ServiceProvider
        .GetRequiredService<ApplicationDatabaseMigrator>()
        .MigrateAsync(cancellationToken);
}
```

After configuration, logging and required telemetry, keep this branch in the main orchestration,
before daemon feature/transport registration. Here `migrationCancellationToken` is supplied by the
application's existing finite-operation cancellation/deadline policy, not a new arbitrary timeout:

```csharp
if (migrateOnly)
{
    AddDatabaseMigration(builder);
    await using var migrationApp = builder.Build();
    await RunDatabaseMigrationAsync(migrationApp.Services, migrationCancellationToken);
    return 0;
}
```

Do not call StartAsync, RunAsync or endpoint mapping on this branch. Failures reach the existing
top-level boundary in the [process outcome example](./process-outcome.md).

## Acceptance Cases

Use synthetic configuration and an isolated migrator substitute to verify invalid daemon selection
with and without the override, no mutation of the configured record, disposal on success/failure,
and absence of daemon startup. A real migration against a configured database needs separate
authorization; helper-only tests do not establish the full bootstrap precedence.
