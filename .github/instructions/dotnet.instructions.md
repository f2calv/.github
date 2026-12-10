---
description: '.NET solution and build structure — Directory.Build.props, solution format, SDK selection, target frameworks and analyzers.'
applyTo: '**/*.csproj,**/*.slnx,**/*.sln,**/Directory.Build.props,**/Directory.Build.targets,**/Directory.Packages.props,**/global.json'
---

# .NET

## Application Project Names

Use these defaults for new projects and explicitly approved naming migrations. Prefer generic
application names over product-qualified variants; reusable capability libraries retain their own
role names. A naming default does not require extracting another project.

`<Prefix>` is the organisation or product namespace prefix, for example `CasCap`.

| Responsibility | Default project name | Boundary |
| --- | --- | --- |
| Application-owned backend | `<Prefix>.Backend` | Not every execution or integration library is the whole backend |
| Shared application composition | `<Prefix>.App.Hosting` | Keep single-host composition application-owned unless sharing is justified |
| Application-owned EF persistence | `<Prefix>.Data` | Not a shared schema or a general DTO collection |
| Test suite | `<subject>.Tests` | Name for the production subject, including executable MTP suites |
| Independently reusable test support | `<subject>.Testing` | Single-suite helpers stay internal to that suite |
| Test-only executable host | `<subject>.TestHost` | Started by tests; not a runnable sample application |
| Runnable sample | `<capability>[.<hosting-style>].SampleApp` | Use `SampleApp` consistently, not alternating `Sample` or `SampleHost`; distinguish real hosting variants when needed |
| Measurement runner | `<subject>.Benchmarks` | Actual benchmark execution, not a default destination for evaluation code |

- A project name does not prescribe a matching namespace. Review project/folder names separately
  from assembly, public namespace, package and executable identities; preserve existing contracts
  unless their migration is explicitly approved.
- Classify responsibilities through the `dotnet-cleanup` inventory/review workflow before renaming
  or splitting projects. An execution module is not automatically the entire application backend.

## Central Build Configuration

- Keep shared MSBuild properties in the root `Directory.Build.props` — root namespace, language version, `ImplicitUsings`, `Nullable`, `GenerateDocumentationFile`, warning policy and `ContinuousIntegrationBuild` for deterministic CI builds.
- Declare one `UserSecretsId` for the whole repository in the root `Directory.Build.props`, as a GUID. Never declare a second one in an individual project file: each distinct identifier creates a separate secrets store, so per-project identifiers scatter the same credentials across several places and make them easy to set in one project and miss in another.
- Changing an existing `UserSecretsId` orphans whatever is already stored under the old one. Check for an existing store before changing it, and migrate the contents rather than silently stranding them.
- Keep individual project files minimal — only project-specific properties and references belong there.
- Generally keep each `ItemGroup` focused on one MSBuild item type. Separate `PackageReference`,
  `ProjectReference`, `InternalsVisibleTo`, `Content` and other item types into their own groups.
  Mix types only when tightly coupled item operations make the grouping clearer; preserve
  conditions and nested item metadata when splitting groups.
- Declare `appsettings*.json` copy, publish and pack metadata as described in the
  [configuration instructions](dotnet.configuration.instructions.md#appsettings-build-items).
- Keep repository-wide generated assembly attributes and `AssemblyMetadata` items in the root
  `Directory.Build.props`. Containerized applications receive `Version` and `SourceRevisionId` from
  the build invocation; expose additional source-revision metadata there rather than repeating it
  in application project files.
- Centralise warning suppressions (`NoWarn`) in `Directory.Build.props`, with a comment naming each suppressed diagnostic and why it is suppressed. Never suppress a diagnostic inline in a project file without a comment.
- Use conditional property groups for cross-cutting project categories rather than repeating settings per project — for example disabling `GenerateDocumentationFile` for test projects, and gating `IsPackable` so packaging is opt-in.

## Language and Compiler Settings

- Enable nullable reference types and implicit usings repository-wide; do not disable either per project without a recorded reason.
- Every .NET repository root `Directory.Build.props` must declare
  `<TreatWarningsAsErrors>true</TreatWarningsAsErrors>` in an unconditional property group so the
  policy applies by default to every project and build configuration. Do not repeat or override the
  property in individual project files.
- Where a specific diagnostic must remain non-fatal, append it to a centrally documented
  `WarningsNotAsErrors` entry so it still surfaces. Use `NoWarn` only when the diagnostic is
  genuinely inapplicable repository-wide and document why it is suppressed.
- A security advisory raised by a transitive dependency that has no direct reference to remove and no fixed upstream release belongs in `WarningsNotAsErrors`, never in `NoWarn` — suppressing it hides a real vulnerability. Record the advisory identifier and why it cannot yet be resolved, and re-check on every dependency bump.

## Analyzers

- Configure analyzer severities in `.editorconfig`, which is the single source of truth for style and analyzer rules; enable `EnforceCodeStyleInBuild` so style rules are enforced by the compiler and not only by the IDE.
- Use the canonical DotNet EditorConfig tranche for warning severities, including `IDE0051`,
  `IDE0052`, `IDE0055`, explicit interface-member accessibility, safe syntax modernizations,
  logging argument cost and the shared naming rules. With `TreatWarningsAsErrors`, promoted
  violations fail builds rather than remaining editor suggestions.
- Treat unused-member and unread-field diagnostics as actionable dead code and remove the flagged members. Do not add them to `WarningsNotAsErrors`.
- Promote other style preferences to warnings only through the `tooling-editorconfig` skill's
  measured tranches.
- Write new code clean at `suggestion` severity too. SonarQube imports Roslyn suggestions such as
  CA1859, CA1873, IDE0037 and IDE0053 as issues, and the Quality Gate fails on any new issue even
  when the build passes.
- Analyzer packages are declared once centrally and flow to every project; do not add them ad hoc per project.

## Solution Format

- Use the modern XML `.slnx` solution format. Convert legacy `.sln` files rather than maintaining the old format alongside.
- Name every solution after the repository, using its exact name including case and hyphens: `<repository-name>.slnx`, or `<repository-name>.sln` until a legacy file is converted. Where Debug and Release variants exist, name them `<repository-name>.Debug.slnx` and `<repository-name>.Release.slnx` instead, without an unsuffixed copy alongside. Rename a mismatched solution with `git mv` and update every script, workflow, task and README that references it in the same change. Forks keep their upstream solution names.
- Add every new test project to the repository's default `.slnx` or `.sln` file in the same change. Do not create a separate test-only solution instead of keeping the default solution complete.
- The Debug solution wires local `ProjectReference` items to sibling libraries; the Release solution uses published `PackageReference` items.
- Prefer the Debug solution for local builds; CI builds the Release solution.

## Target Frameworks

- Libraries intended for wide consumption multi-target the supported .NET releases; applications target a single framework.
- A change that compiles on one target framework must be verified on every target framework before it is considered done.
- Use the `dotnet-upgrade` skill's release-verified library/language matrix when retiring targets;
  preserve .NET 10 compatibility while introducing .NET 11 assets and source modernizations.
- Native AOT is an explicitly selected executable deployment mode, not a library TFM policy.
  Use the `dotnet-aot` skill before setting `PublishAot` or promising `IsAotCompatible`.

## SDK Selection

- Keep `sdk.allowPrerelease` set to `false` in tracked `global.json` files. Do not pin `sdk.version` or `sdk.rollForward`; select the SDK in CI or in a dedicated local environment.
- Keep `global.json` when it configures repository-wide .NET CLI behaviour without pinning an SDK.
  Every .NET repository's root `global.json` selects the test runner with
  `{ "test": { "runner": "Microsoft.Testing.Platform" } }`, even before it has tests; use the
  `dotnet-test-platform` skill for test project setup and migration.

## Verification

- After any refactoring, build the **entire solution** rather than only the affected project, so compilation errors in dependent projects surface immediately.
- Where Debug and Release solutions both exist, build the Debug solution locally; it is the one wired to local project references.
- Restore the selected configuration before using `--no-restore` when project/package references are
  configuration-conditional. Assets restored for another configuration can otherwise surface both
  the published package and local project assembly and create a false duplicate-reference failure.
- Serialize restore, build, test builds and any approved cleanup across project-reference graphs
  sharing output directories, including sibling dependencies. Use the same coordination boundary
  (the same named mutex where one exists) for cleanup too; separate solution roots do not isolate
  outputs. Never clean shared artifacts or stop another session's processes without approval.
- After assembly renames, investigate loader failures against the current runtime assets and
  `deps.json`. Assembly discovery can find retired DLLs left in existing output folders; remove only
  confirmed orphan build artifacts rather than restoring obsolete compatibility dependencies.
- Ask before running a build.
