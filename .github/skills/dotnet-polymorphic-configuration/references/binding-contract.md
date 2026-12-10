# Polymorphic Binding Contract

Use this reference for the discriminator example, merged-configuration bridge, recursive validation
and acceptance cases. The [entry point](../SKILL.md) defines the binding workflow and scope.

## Discriminator Contract

This illustrative contract targets .NET 10+ using the public `CasCap.Common.Abstractions` package
as an example library for the root section contract; equivalent libraries may serve.
System.Text.Json polymorphism itself is available from .NET 7 onward; use the consuming
repository's supported target framework and equivalent section contract when adapting it.

```csharp
using CasCap.Common.Abstractions;
using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

[JsonPolymorphic(TypeDiscriminatorPropertyName = "$type")]
[JsonDerivedType(typeof(IntervalTaskConfig), "interval")]
[JsonDerivedType(typeof(BatchTaskConfig), "batch")]
public interface ITaskConfig;

public sealed record IntervalTaskConfig : ITaskConfig
{
    [Range(1, 86400)]
    public int IntervalSeconds { get; init; } = 60;
}

public sealed record BatchTaskConfig : ITaskConfig
{
    [Range(1, 1000)]
    public int BatchSize { get; init; } = 100;
}

public sealed record ProcessingConfig : IAppConfig
{
    public static string ConfigurationSectionName => "Processing";

    public ITaskConfig[] Tasks { get; init; } = [];
}
```

The corresponding configuration section fragment is:

```json
{
  "Processing": {
    "Tasks": [
      { "$type": "interval", "IntervalSeconds": 30 },
      { "$type": "batch", "BatchSize": 50 }
    ]
  }
}
```

Each array element deserializes to its declared concrete DTO. A separate strategy family needs its
own interface/base contract and discriminator map. A discriminator names the DTO shape, not a DI
registration. Treat changes to discriminator names or derived properties as configuration-contract
changes.

## Configuration-to-JSON Bridge

The binding flow is:

```text
merged IConfiguration section
  -> reconstructed JsonObject / JsonArray / JsonValue
  -> JsonSerializer deserialization to the root DTO
  -> graph validation
  -> options registration
```

Implement or reuse a recursive section-to-`JsonNode` conversion with an explicit shape contract:

- Enumerate `GetChildren()` from the merged section. Do not serialize `IConfiguration` itself.
  Configuration flattens JSON into hierarchical string-valued keys; the original JSON tokens
  are not generally recoverable.
- Distinguish objects, arrays and dictionaries using the target DTO contract or a documented
  restricted shape. An all-numeric key set is ambiguous: it may represent an array or a dictionary.
  If numeric-key inference is used, constrain where it applies, sort numerically with invariant
  parsing and decide how sparse indexes are handled. Do not silently compact them unless that is
  the agreed contract.
- Emit `$type` before ordinary object members. Configuration enumeration does not preserve source
  JSON property order. Newer System.Text.Json versions offer `AllowOutOfOrderMetadataProperties`;
  use it only after checking target support and buffering implications. Ordering metadata first
  avoids requiring that option.
- Preserve discriminator values and string-valued properties exactly. A blanket bool/long/double
  inference can corrupt strings such as `"00123"` or `"true"` and lose decimal precision. Prefer
  target-aware conversion or narrow converters for known scalar types. If retaining an existing
  heuristic bridge, document its restricted input domain and test the actual supported values.
- `JsonNumberHandling.AllowReadingFromString` can support numeric DTO properties from configuration
  strings; it does not convert string booleans. Configure enum conversion explicitly when enum
  names are allowed. Use invariant numeric parsing and avoid a double intermediary for decimals.
- Treat missing sections, explicit null, empty strings, empty objects and empty arrays deliberately.
  Provider/runtime versions may represent them differently; a leaf is not automatically null
  merely because its value is empty. Do not silently turn an invalid required section into a
  default options instance.
- Providers merge individual array index keys, not whole arrays atomically. A shorter override may
  retain earlier indexes. Changing only `$type` can also retain properties of the previous subtype.
  Test both cases; require a deliberate replacement policy where whole-list replacement is needed.
- Fail with the affected configuration path and a safe reason. Do not dump raw JSON, secret-bearing
  values or serializer exception details into logs.

The bridge is not a general lossless JSON round-trip. Where distinctions have already been lost by
providers, constrain the configuration contract or choose a deliberately different representation;
do not invent values to make deserialization succeed.

## Validation and Options Registration

- Deserialization selects concrete types; it does not execute DataAnnotations validation.
  C# `required`/JSON required-member handling is also distinct from semantic `[Required]` or
  `[Range]` validation.
- `Validator.ValidateObject(..., validateAllProperties: true)` validates the current object, not
  its complete nested graph. `ValidateDataAnnotations()` likewise does not recursively validate
  every child. `[ValidateObjectMembers]` and `[ValidateEnumeratedItems]` are consumed by the options
  validation source generator, not automatically by a manual DataAnnotations call.
- Validate nested objects, collection elements and dictionary values explicitly, with paths that
  identify the failing element. Dispatch on the actual derived type so subtype-specific rules
  are enforced. Include `IValidatableObject` cross-property rules. If using generated validators,
  verify concrete subtype coverage rather than assuming interface annotations are sufficient.
- Preserve registered `IValidateOptions<T>` validators. Prefer integrating custom deserialization
  into the existing options pipeline with startup validation. A loader that validates manually
  must invoke all relevant validators explicitly; replacing registration with
  `Options.Create(config)` bypasses normal factory-driven validation.
- A singleton `IOptions<T>` created with `Options.Create` is a startup snapshot. It does not provide
  reload, named options, post-configuration or automatic validator execution. Use it only when that
  is the intended contract and validation has already succeeded.
- Check assembly scans and conventional `.BindConfiguration(...)` calls. Exclude specially bound
  roots from ordinary binding, or route them through one supported loader; registration order
  must not cause the interface graph to be rebound by the standard binder.

## Verification and Reporting

Ask before running tests. With approval, use the consumer's existing test tooling and synthetic,
credential-free configuration. Verify concrete runtime types and property values, not just a
non-null root. Cover:

- Every declared subtype and multiple mixed elements in one array.
- Missing, unknown and incorrectly cased discriminator values according to the agreed contract.
- Provider precedence, metadata ordering, more than ten indexes, sparse indexes and numeric-key
  dictionaries where supported.
- String booleans, enum names, decimal precision, numeric-looking strings, null/empty/missing values
  and defaults using the actual supported providers and runtime.
- Shorter array overlays and subtype changes at the same index, including stale properties.
- Invalid subtype-specific annotations, nested and dictionary paths, cross-property rules,
  activation policy and registered options validators.
- Startup failure for invalid configuration, single registration and the intended snapshot/reload
  behaviour. Include serializer source-generation metadata if trimming/AOT is supported.

Report the discriminator map, binding route, validation coverage, provider/collection limitations,
checks performed and remaining gaps. Do not claim reload support or runtime verification from
source inspection alone; do not commit, publish or deploy as a side effect.
