# Native MTP Command Syntax

Read before writing or changing any test command, filter or discovered-selection check.

## Command Syntax

- Run from the repository containing the intended `global.json`; an absolute `--project` path does
  not select that file for SDK/test-runner discovery when the current directory is elsewhere. The
  symptom is `dotnet test` falling back to VSTest and rejecting `--project` with `MSB1001`.
- Restore the selected configuration before switching native project commands. Stale assets from
  another configuration can make an actual xUnit/MTP project appear to use VSTest; inspect evaluated
  runner properties and current assets before changing runners.
- Use the .NET 10 native command: `dotnet test --project <path.csproj>` or
  `dotnet test --solution <path.slnx>`. Never pass a project or solution as a bare positional
  argument, and do not use `dotnet run` as the normal test command.
- Pass MTP and xUnit v3 arguments directly, without the legacy `--` separator. Use `--filter-class`,
  `--filter-method`, `--filter-trait`, `--filter-not-trait`, `--coverage` and
  `--coverage-output-format cobertura`. Never use VSTest `--filter`, `--collect`, `--logger` or
  coverlet MSBuild properties.
- Use verified fully qualified class names or class-prefix filters such as
  `--filter-class Example.Tests.Leadership*`. Method selectors also require the fully qualified
  method name, for example `--filter-method Example.Tests.AuthenticationTests.CachedSession`;
  a bare method name can select zero tests even alongside a class filter. Verify narrow live-test
  selectors with `--list-tests` before execution. Since `--list-tests` accepts an optional output
  format, put it after the selectors (for example, `--filter-class Example.Tests.Case --list-tests text`)
  so it cannot consume a following option as its format. To union several classes, pass multiple patterns
  after one `--filter-class`; do not repeat the option or join names with `|`. Class wildcards belong
  only at the beginning and/or end of each pattern. Prefer explicit classes when a broad prefix
  would also select separately gated infrastructure/live cases. Verify the discovered selection
  against the repository's runner version and require a nonzero executed-test count.
  Class and method selectors intersect; they do not form a union. To combine complete classes
  with selected methods from another class, use one `--filter-method` list containing fully
  qualified `Namespace.Class.*` and method patterns, without a conflicting class selector.
- Record the actual native selected/discovered and passed/failed/skipped totals for the current
  command and source. Expanded theory/category cases can differ from substitute diagnostics; do not
  hardcode an old substitute count as the native acceptance criterion or equate exit zero with the
  expected selection.
