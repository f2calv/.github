---
name: dotnet-mcp
description: 'Create, modify, modernize, or audit .NET MCP server tools, protocol prompts, registration, options, DTOs and tests, including Mcp-named files and Mcp folders. Covers read-only Streamable HTTP, live state, bounded history, privacy and protocol validation. Use when adding or changing MCP tools, prompts or their registration in a .NET server.'
argument-hint: 'mode={create|update|audit} [scope=application]'
---

# .NET HTTP MCP

Expose a deliberately small, read-only-by-default application surface through the official MCP C# SDK.
Reuse the application's running services and persistence; do not build a second application,
an arbitrary database console, or an unrestricted remote administration endpoint.

## Modes and prerequisites

| Mode | Outcome |
| --- | --- |
| `create` | Add an opt-in HTTP endpoint, explicit query tools, configuration, documentation, and proposed validation |
| `update` | Modernize an existing endpoint against the selected stable SDK and preserve intended contracts |
| `audit` | Make no edits; report evidence, risks, missing coverage, and a bounded remediation plan |

1. Read the target repository instructions, status, existing MCP implementation, configuration,
   service registrations, role selection, persistence code, and relevant tests before editing.
   Preserve unrelated changes. Work only in the requested repository scope.
2. Read [MCP naming and descriptions](../../instructions/dotnet.mcp.instructions.md), the sole
   authority for tool names and `[Description]` conventions. Do not copy those rules into this skill.
   Also apply the shared [.NET](../../instructions/dotnet.instructions.md),
   [C#](../../instructions/dotnet.csharp.instructions.md),
   [configuration](../../instructions/dotnet.configuration.instructions.md),
   [NuGet](../../instructions/dotnet.nuget.instructions.md), and
   [testing](../../instructions/dotnet.testing.instructions.md) instructions as applicable.
3. Agree a read-only first scope: typically runtime snapshots and narrowly scoped persisted history.
   Sending messages, changing settings, retries, queue consumption, workflow execution, arbitrary
   SQL, shell commands, and generic file access are out of scope unless separately authorized.
4. Do not run tests or make live service/data reads without explicit approval. An MCP connection
   can disclose data to the client/model even when every tool is read-only. Use synthetic local
   fixtures for approved validation; never discover capabilities by reading production history.

## Workflow

1. **Align MCP-specific file coverage.** Apply the
   [content inventory and file-scope procedure](references/server-composition.md#align-file-scope),
   distinguishing static glob matches from actual editor activation.
2. **Refresh package and protocol evidence.** Follow the
   [SDK research procedure](references/server-composition.md#refresh-the-sdk-evidence) before
   implementation or modernization. Consult its [API evidence](references/server-composition.md#api-evidence)
   against the selected release rather than treating the checked example version as a permanent pin.
3. **Design and gate the supported boundary.** Apply
   [feature/role and transport/discovery composition](references/server-composition.md#design-the-boundary).
   Use the [read-only runtime example](examples/read-only-runtime.md) for connected wiring.
   For separately approved writes, load [authorized actions](references/authorized-actions.md)
   before extending that boundary.
4. **Shape outputs through the bounded-results contract.** Read
   [results](references/results.md) for live detached snapshots, channel-scoped history,
   server-enforced bounds, disclosure, structured content, errors and cancellation.
5. **Choose the HTTP security boundary before exposing the endpoint.** Apply
   [HTTP exposure and client configuration](references/http-security.md), including Origin checks,
   deployment isolation and client configuration.
6. **Verify the protocol, not just methods.** Use
   [protocol validation](references/validation.md) with approved synthetic fixtures, then follow
   [handoff and maintenance](references/server-composition.md#handoff-and-maintenance) to distinguish
   static, compiled, protocol-tested and live-client evidence.

## Maintaining This Skill

* ModelContextProtocol C# SDK version, transport options and attribute names, with their API
  evidence links.
* Route naming and description corrections to their linked authority, not here; do not create
  duplicate convention lists.
* Compile the worked example against its stated SDK version and repeat the fixture-backed wire
  checks when registration, transport, serialization or error behavior changes.
