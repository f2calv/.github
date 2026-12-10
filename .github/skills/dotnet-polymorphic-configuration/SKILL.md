---
name: dotnet-polymorphic-configuration
description: 'Design, implement, audit or troubleshoot polymorphic .NET configuration using System.Text.Json discriminators. Use for heterogeneous interface/base-class DTO arrays, $type, JsonPolymorphic, JsonDerivedType, IConfiguration-to-JsonNode bridges, IAppConfig-style loaders, options registration and recursive startup validation. Not arbitrary CLR type loading or runtime strategy execution.'
argument-hint: '[design|apply|audit|diagnose] [configuration section or options type]'
---

# .NET Polymorphic Configuration

Bind a configuration graph containing different DTO implementations without losing configuration
provider precedence or assuming the standard binder understands JSON polymorphism.

## Authorities and Scope

- Follow the [configuration instructions](../../instructions/dotnet.configuration.instructions.md)
  for provider ordering, defaults, startup validation and snapshot/reload policy, and the
  [C# instructions](../../instructions/dotnet.csharp.instructions.md) for implementation conventions.
- System.Text.Json owns discriminator-based deserialization. The standard
  `Microsoft.Extensions.Configuration` binder does not honour `[JsonPolymorphic]`,
  `[JsonDerivedType]` or JSON converters when binding an interface-typed property.
- An application marker such as `IAppConfig` may select the section and registration path; it does
  not enable polymorphism. Keep DTO selection separate from constructing executable services.
- Use the official [polymorphism guide](https://learn.microsoft.com/en-us/dotnet/standard/serialization/system-text-json/polymorphism)
  and [options guide](https://learn.microsoft.com/en-us/dotnet/core/extensions/options) when checking
  framework-specific behaviour.

## Workflow

1. Establish mode: `audit` and `diagnose` are read-only; `design` proposes a contract; `apply`
   implements the requested binding path and its consumers.
2. Trace the root options type, nested interface/abstract properties, derived DTOs, section name,
   providers, options scans, validators and consumers. Search for a shared JSON bridge before
   adding another. Apply the configuration instructions' section contract to the root and use
   `TConfig.ConfigurationSectionName` to select the merged subtree, including in custom loaders;
   do not infer its path from the CLR type name. Determine which properties genuinely require
   heterogeneous types.
3. Define a finite discriminator map on each interface/base class. Use stable domain-neutral
   string identifiers, not assembly-qualified CLR names. Reject unknown discriminators; do not
   fall back to another DTO or resolve arbitrary types with `Type.GetType`. Use the
   [discriminator contract example](references/binding-contract.md#discriminator-contract) when
   defining DTOs and their configuration fragment.
4. Choose how to reconstruct the merged configuration subtree using the
   [bridge contract](references/binding-contract.md#configuration-to-json-bridge).
   Do not deserialize only the base settings file and thereby bypass environment variables,
   secrets providers, command-line overrides or other configured providers.
5. Deserialize using explicitly configured System.Text.Json options. Match the application's
   property-name, enum, number, date and converter contracts; do not assume configuration-binder
   conversion rules are identical to serializer rules.
6. Validate the complete relevant graph, including concrete derived DTOs, then register it once.
   Preserve application-specific activation rules rather than assuming inactive entries are valid
   or that every inactive template must be fully populated. Apply
   [validation and options registration](references/binding-contract.md#validation-and-options-registration).
7. Update affected configuration examples, registrations and consumers together. Consider extracting
   a reusable bridge into an existing shared configuration library when there are real consumers;
   keep application-specific discriminator maps and activation policy local.
8. Follow [verification and reporting](references/binding-contract.md#verification-and-reporting)
   for approved provider, collection, subtype, startup and serializer acceptance cases.

## Maintaining This Skill

- Recheck configuration-provider null/empty and array-overlay behaviour when supported .NET versions change.
- Recheck System.Text.Json metadata ordering, unknown-type behaviour, scalar converters and AOT support.
- Extend synthetic acceptance cases when another consumer reveals a shape or validation boundary.
- Keep generic bridge mechanics in the binding reference and provider ordering/options policy in
  the configuration instructions.
