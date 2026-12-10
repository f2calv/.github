---
name: dotnet-blazor
description: 'Create, extend, audit or troubleshoot Blazor Web App frontends: render-mode choice, co-hosted WebAssembly client projects, component libraries, typed API clients, OIDC cookie authentication, antiforgery, multi-replica assets and Data Protection, and component or browser tests. Use when building or reviewing a Blazor UI, its sign-in or its client and server split.'
---

# Blazor Frontend

Add or change a Blazor frontend with an explicit render-mode decision, a thin component layer over
authorized HTTP APIs and a deployment that survives several replicas. Verify current framework and
package behavior while implementing; do not rely on remembered template output.

## Authorities

- [Blazor instructions](../../instructions/dotnet.blazor.instructions.md) own component invariants.
- [C# instructions](../../instructions/dotnet.csharp.instructions.md) own types, DI, cancellation and
  logging. [Web API instructions](../../instructions/dotnet.webapi.instructions.md) and the
  [Web API skill](../dotnet-webapi/SKILL.md) own the controllers the frontend calls.
- [Configuration instructions](../../instructions/dotnet.configuration.instructions.md) own options
  and secret placement. [Testing instructions](../../instructions/dotnet.testing.instructions.md) own
  test approval and layout.
- [Container images](../containers-images/SKILL.md) owns Dockerfiles that publish the host.
- [OIDC app registration](../identity-oidc-registration/SKILL.md) owns identity-provider registrations,
  client secrets and reverse-proxy callback setup.

Keep application-specific choices, such as one application's render mode or tenant model, in that
repository's own instructions rather than in these shared files.

## Workflow

1. **Establish the host and caller context.** Use the
   [context inventory](references/frontend-workflow.md#1-establish-the-context) to trace middleware,
   authentication schemes, APIs and deployment before editing.
2. **Choose the render mode deliberately.** Apply the
   [render-mode decision table](references/frontend-workflow.md#2-choose-the-render-mode), including
   prerendering and the cost of server circuits.
3. **Scaffold from current framework evidence.** Follow the
   [co-hosted template procedure](references/frontend-workflow.md#3-scaffold-from-the-current-template)
   for solution wiring, route fallbacks, browser runtime isolation and container-published assets.
4. **Install one component library through its current guide.** Apply
   [component-library setup](references/frontend-workflow.md#4-add-the-component-library), including
   fingerprinted assets, fonts and analyzer compatibility.
5. **Keep the browser boundary explicit.** Follow the
   [API boundary](references/frontend-workflow.md#5-build-the-api-boundary) for screen DTOs,
   typed clients and server-authorized route targets.
6. **Compose browser identity without breaking machine callers.** Apply the
   [host-owned cookie and antiforgery procedure](references/frontend-workflow.md#6-authenticate-with-a-host-owned-cookie)
   before adding login/logout, session endpoints or cookie mutations.
7. **Establish the replica contract.** Use
   [multi-replica preparation](references/frontend-workflow.md#7-prepare-for-several-replicas) for
   shared protected keys, callbacks, rolling assets and affinity-free operation.
8. **Verify with the appropriate execution approval.** Apply the
   [host/component/browser test guidance](references/frontend-workflow.md#8-test) and
   [publication, asset and accessibility checks](references/frontend-workflow.md#9-validate-and-document).
   Report which supported paths and replica scenarios were actually verified.

## Maintaining This Skill

- Current Blazor templates, render modes, client asset publication and component-library setup.
- OIDC cookie handling, antiforgery and multi-replica asset/Data Protection behavior.
