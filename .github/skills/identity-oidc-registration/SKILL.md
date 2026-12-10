---
name: identity-oidc-registration
description: 'Create, rotate, audit and troubleshoot OpenID Connect sign-in registrations for self-hosted web applications with Microsoft Entra ID or Google Workspace: redirect URIs, secrets in a secret store, user assignment, claims for authorization, reverse-proxy callbacks, and moving an internal host to a public domain. Use when a sign-in registration is created, rotated, broken or moved.'
---

# OIDC App Registration

Register a self-hosted web application with an identity provider so people sign in with OpenID
Connect, store its secret safely, and keep the registration aligned with the host as it moves
between private and public domains. Use Microsoft Entra ID or Google Workspace; the application
code, ingress and deployment configuration are the same for both apart from the claims used for
authorization.

## Authorities

- [Workflow instructions](../../instructions/workflow.instructions.md) own credential handling and
  public-repository confidentiality. Registration identifiers, tenant IDs and real hostnames belong
  only in private deployment configuration.
- [Configuration instructions](../../instructions/dotnet.configuration.instructions.md) own where
  settings and secrets live for .NET applications.
- [Blazor frontend](../dotnet-blazor/SKILL.md) owns the host-side cookie, antiforgery and
  multi-replica rules for a Blazor application that signs users in this way.

Creating a registration, granting consent and writing a secret change shared identity state. Do them
only when the user has asked for the registration, and report the identifiers you created.

## Resource Loading

| When | Read |
| --- | --- |
| Every registration or audit | [Contract](references/registration-and-operations.md#1-establish-the-contract) and [provider/claim comparison](references/registration-and-operations.md#2-choose-the-provider-and-authorization-claim) |
| Microsoft Entra ID | [Entra registration commands](references/registration-and-operations.md#3-register-with-microsoft-entra-id) |
| Google Workspace | [Console registration and authorization](references/registration-and-operations.md#4-register-with-google-workspace) |
| Creating or rotating a credential | [Secret-store handoff](references/registration-and-operations.md#5-store-the-secret-without-exposing-it) and [rotation/removal](references/registration-and-operations.md#8-rotate-and-remove) |
| Preparing or exposing a host | [Proxy/host preparation](references/registration-and-operations.md#6-prepare-the-reverse-proxy-and-host) and [verification](references/registration-and-operations.md#7-verify-before-exposing-the-deployment) |
| Moving to a public name or diagnosing failure | [Domain migration](references/registration-and-operations.md#moving-a-private-host-to-a-public-domain) and [troubleshooting](references/registration-and-operations.md#troubleshooting) |

## Workflow

1. **Establish the browser-facing contract.** Load the contract checklist before creating anything:
   public origin, callback paths, forwarded scheme, authorized users/claim and the deployment's
   secret-store naming. Reuse one registration per application/environment, not across unrelated apps.
2. **Choose the provider and stable identity.** Apply the provider table, including guest and
   outside-domain handling. Authorization and audit identity must follow the actual provider's
   immutable claim rather than assuming email or Entra's `oid` exists everywhere.
3. **Register with the selected provider.** Follow only its provider-specific procedure:
   Entra creation/Graph patches, assignment and consent, or Google's console consent/client setup.
   Preserve the documented authorization-code/PKCE and application authorization requirements.
4. **Hand credentials to the secret store.** Follow the secret-handling recipe and expiry rules
   without printing secrets or placing them in command arguments or tracked configuration.
   Put non-secret deployment settings in the private deployment configuration.
5. **Prepare and verify the host.** Complete proxy/cookie/startup preparation and exact-image
   redirect checks before exposure. Verify the deployed sign-in requirement and interactive
   assigned/unassigned-account behavior; configuration alone does not establish a working flow.
6. **Operate the registration deliberately.** Use the rotation/removal sequence when credentials
   change or an app retires. For a public-domain move, follow the separate migration checklist
   before announcing the host; reachability must not weaken authorization.
7. **Report actual outcomes.** Identify created registrations and verification performed without
   exposing secret values. Use the diagnostic table for unresolved callback, consent, assignment
   or ingress failures rather than treating registration creation as successful deployment.

## Maintaining This Skill

- Entra and Google registration workflows, assignment, consent and supported authorization claims.
- Secret rotation, redirect URI matching and reverse-proxy callback requirements.
