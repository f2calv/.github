---
name: tooling-editorconfig
description: 'Audit, generate, align, tighten and validate .editorconfig files across repositories: shared language profiles, drift checks, .NET analyzer enforcement, formatting fallout and staged cross-repository rollouts. Use when an .editorconfig is missing, drifting or being tightened; C# source cleanup belongs to dotnet-cleanup.'
argument-hint: '[repositories=current-workspace|path,...] [mode={audit|generate|check|tighten}] [profile={Base|DotNet|Go|Python|Rust|Terraform}]'
compatibility: 'Generation requires PowerShell 7.6. .NET tightening requires a compatible .NET SDK and repository build entry point.'
---

# EditorConfig Management

Before running bundled PowerShell scripts, follow the [runtime preflight](../skill-library/references/powershell-runtime.md).

Manage tracked root `.editorconfig` files from the central composable fragments. Keep the universal
text policy consistent, preserve formatter ownership, and tighten analyzer policy in measured
tranches whose complete fallout can be fixed and validated together.

## Scope And Safety

- Limit fleet operations to explicit repository paths or the active workspace folders. Never infer
  scope by enumerating a parent clone directory.
- Treat every Git repository independently. Inspect its instructions, active branch, working tree,
  build entry point, language manifests, and existing `.editorconfig` before editing.
- Never overwrite or stage unrelated changes. Preserve existing user edits and generate into the
  current working tree only after identifying the intended profile and exceptions.
- Audit before editing. Report missing files, profile drift, deliberate overrides, text-hygiene
  violations, build-policy gaps, and expected cleanup surface.
- Generated `.editorconfig` files remain tracked in each repository. EditorConfig has no import
  mechanism, so consumers must not depend on the central checkout at editor startup.
- Do not install hooks or format an entire repository speculatively. Apply mechanical cleanup only
  after measuring violations and keep it separate from behavioral changes.
- Obtain any approval required by the workspace rules before running builds or tests.

## Resource Loading

| When | Read |
| --- | --- |
| Selecting a profile or its source | [Central sources, baseline and profile selection](references/generation-and-rollout.md#central-sources) |
| Auditing, generating or checking | [Detailed workflow](references/generation-and-rollout.md#required-workflow), steps 1–3 |
| Applying cleanup or tightening .NET rules | [Mechanical cleanup](references/generation-and-rollout.md#4-apply-mechanical-cleanup) and [enforcement](references/generation-and-rollout.md#5-tighten-net-enforcement) |
| A repository needs an override | [Scoped override example](examples/scoped-override.md) and [migration fragment](templates/ef-migrations.editorconfig) |
| Validating or publishing a tranche | [Validation](references/generation-and-rollout.md#6-validate), commit/publish and reporting sections |

## Workflow

1. **Establish scope and audit policy.** Follow the detailed workflow's first two steps. Select the
   profile from owned tracked source, check formatter/build ownership and measure hygiene without
   rewriting files. For .NET, check the proven reference baseline before rolling out its profile.
2. **Generate or check from central fragments.** Use the exact commands in
   [step 3](references/generation-and-rollout.md#3-generate-or-check). Preview writes, preserve
   documented ordered overrides and immediately check generated output against the same inputs.
   Change shared policy in fragments, not generated consumer files.
3. **Apply only measured mechanical cleanup.** Load
   [step 4](references/generation-and-rollout.md#4-apply-mechanical-cleanup) before formatting.
   Respect syntax owners, Markdown line breaks and project/diagnostic-family routing for
   multi-target .NET rather than speculative solution-wide fixes.
4. **Tighten in reviewable tranches.** Load
   [step 5](references/generation-and-rollout.md#5-tighten-net-enforcement) for the exact build
   properties, disabled/deferred rules, migration exceptions and temporary-relaxation conditions.
   A relaxation does not excuse new SonarQube issues.
5. **Validate every affected repository.** Complete
   [step 6](references/generation-and-rollout.md#6-validate), including generated equality,
   effective policy, structured-file checks and authorized build/test coverage. Record environment
   blockers rather than claiming unsupported platforms passed.
6. **Publish only when requested, then report coverage.** Follow
   [step 7](references/generation-and-rollout.md#7-commit-and-publish) and the reporting checklist.
   Separate central policy from consumer rollouts and substantial mechanical from behavioral work.

## Maintaining This Skill

- The .NET reference baseline and profile contents whenever analyzer severities are promoted.
- Formatting fallout and rollout steps learned in each cross-repository tranche.
- Keep the scoped example and its generator regression aligned; verify effective analyzer scope
  separately from generated-file equality.
- Preserve standalone generation for every profile when moving the generator or its fragments.
