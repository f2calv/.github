# Language Mappings

Implement the same capability, absence, errors, authorization, cancellation, ownership and
substitution contract in each language. Select mechanisms from the target project's existing
runtime and conventions; names alone do not prove dependency direction or provider conformance.
Use the [lookup example](../examples/provider-substitution.md) and its cases as the shared behavioral
contract, not as a requirement to duplicate its C# types.

## .NET

Follow the [C# instructions](../../../instructions/dotnet.csharp.instructions.md). Put a small
application-owned interface and DTOs at the use-case boundary; let concrete adapters implement it.
Pass `CancellationToken` through cancellable operations and map expected absence separately from
dependency failure. Wire implementations at the composition root using existing DI lifetimes.
Check project references as well as exposed signatures; do not leak `IQueryable`, EF entities,
HTTP responses or SDK exceptions through the port.

## Python

Follow the [Python instructions](../../../instructions/python.instructions.md). Use a focused
`typing.Protocol` where structural substitution is useful, or an existing abstract base class
where runtime behavior requires it. Type application-owned request and result records; return
`None` only for documented absence and preserve exception causes when translating failures.
For async work propagate task cancellation and release owned resources with `async with` or
`finally`; do not turn cancellation or provider errors into an absent result.

Inject the adapter at the entry point or application factory without a mandatory DI framework.
Inspect imports and annotations for SDK or ORM leakage. Parameterize the common behavioral cases
over adapters or factories with the existing test framework, and test the real provider separately.

## Rust

Follow the [Rust instructions](../../../instructions/rust.instructions.md). Define an
application-owned trait and domain types at the boundary; use generics or trait objects according
to actual runtime selection, ownership and object-safety needs. Express absence as
`Result<Option<T>, E>` when failure remains possible, and translate recognized provider errors
without discarding useful safe context. Keep transport and ORM types out of trait signatures.

Async trait methods, boxed futures and `dyn` compatibility depend on the target toolchain and
existing libraries; verify the chosen dispatch strategy instead of assuming they are interchangeable.
Make ownership and cancellation behavior explicit: dropping a future can stop waiting without
undoing an external mutation. Wire the concrete adapter in the composition root and run common
behavioral cases against each supported implementation with isolated provider-specific tests.
