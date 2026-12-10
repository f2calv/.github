# Exception Audit and Classification

Read during audit to classify each throw site and justify area types from actual consumers.

## Audit

1. Inventory every `throw new <Type>(` in non-test source, excluding `bin`, `obj` and EF
   `Migrations`, and group the sites by repository, project folder, file and type:

   ```powershell
   Get-ChildItem src -Recurse -Filter *.cs |
       Where-Object FullName -notmatch '\\(bin|obj|Migrations)\\|Tests?\\' |
       Select-String -Pattern 'throw new (\w+)\(' -AllMatches |
       ForEach-Object { foreach ($m in $_.Matches) { [pscustomobject]@{ Type = $m.Groups[1].Value; File = $_.Path; Line = $_.LineNumber } } } |
       Group-Object Type | Sort-Object Count -Descending
   ```

2. Flag forbidden types: `Exception`, `SystemException`, `ApplicationException`,
   `NullReferenceException`, `IndexOutOfRangeException`.
3. Flag misclassified domain-exception-base sites. These are the common ones:
   - "not set", "not initialised", "please call X first" or "was not given" guards are object state,
     so use `InvalidOperationException`; so are mutually exclusive constructor inputs supplied
     together or not at all, and a missing embedded resource;
   - a bad method argument, including an unusable path or a conflicting dictionary key, uses the
     `ArgumentException` family with `paramName`;
   - a failed parse of a string uses `FormatException`;
   - a `switch` default for an unhandled subtype uses `NotSupportedException`, or `UnreachableException`
     when every subtype is handled;
   - bad data read from a file or export uses `InvalidDataException`, or an area exception when
     callers must tell it apart;
   - a site that already has an area type in the same package, such as an API client's
     `<Provider>Exception` or a `<Area>ConfigurationException`, uses that type;
   - options checked imperatively belong in options validation (`IValidateOptions<T>`,
     `IValidatableObject` and `ValidateOnStart()`), which surfaces `OptionsValidationException`;
   - a startup or composition check that options validation cannot express (no enabled feature, no
     registered sink, a null bound section, a registration helper returning null because a
     connection is unconfigured, mutually exclusive settings) uses the shared
     `ConfigurationException`;
   - a translating `catch` that drops the cause or copies `e.Message` keeps the type but passes the
     original as `InnerException` with a fixed message.
4. Cluster the remaining domain-exception-base sites by failure area: the subsystem plus the condition
   a caller, retry policy, health check or log query would want to distinguish. Read each message;
   the file name alone is not evidence.
5. A cluster is a candidate for an area exception when it has about three or more sites, or fewer
   with a concrete consumer that must distinguish it. Record the name, base type, owning project,
   site count and the consumer or query that benefits.
6. Report forbidden types, misclassified sites and candidates. Ask before `apply`, because new
   public exception types in a published package are an API addition and a release-train change.
7. When a consumer must adopt a new shared type before the package is published, confirm the
   approach: consumers that substitute the shared library by project reference in Debug compile
   against it immediately, while their Release and CI builds fail until the release train
   publishes it.

## Reference Area Types

| Type | Shape | Why it earned a type |
| --- | --- | --- |
| `ConfigurationException` | Sealed, beside the shared base | Startup and composition checks that options validation cannot express, in every consumer |
| `<Area>Exception` with stage leaves | Non-sealed area base; one sealed leaf per stage a caller or log query separates | Many integrity failures in one subsystem, roughly 100 sites |
| `<Protocol>Exception` | Non-sealed area base; existing mismatch types re-parented under it | Recurring protocol-ordering failures across a client and server |
| `<Provider>Exception` | Sealed, in the provider client project | Recurring provider failures a caller or log query separates |
| `CachingException` | Rejected | One site, a missing embedded script, which is `InvalidOperationException` |
