---
name: tooling-git-files
description: 'Create, update, audit and standardize .gitignore, .gitattributes and optional Git metadata files. Use when bootstrapping repositories, refreshing the upstream VisualStudio ignore template, organizing custom rules, choosing line endings or planning fleet alignment. Local/global exclusion semantics belong to tooling-local-overrides; GitHub settings belong to github-repository-baseline.'
---

# Git Repository Files

Own the shared policy for tracked Git housekeeping files. Keep policy here, not in copied
repository instructions or a second template maintained by this library. Fetch upstream templates
when applying the workflow; do not bundle a snapshot that silently becomes stale.

## Scope and Boundaries

- Modes are **audit** (read-only), **align** (approved repositories) and **bootstrap** (new repository).
- Creating or approving this skill does not authorize applying it to other repositories. Resolve
  the repository set explicitly before a fleet run; never discover scope by enumerating a parent
  directory. Approval to edit files does not authorize commits, pushes or global Git configuration.
  A request about this session's changes covers only repositories changed in this session.
- Inspect each checkout independently and preserve unrelated edits and staging. If concurrent work
  changes an affected file, reconcile it explicitly rather than overwriting it.
- [Local overrides](../tooling-local-overrides/SKILL.md) owns ignore semantics, checkout-local and
  global exclusions, tracking checks and their safety boundaries. Load its
  [semantics and inspection procedure](../tooling-local-overrides/references/ignore-and-overlay-procedures.md#git-ignore-semantics)
  before choosing or changing ignore rules.
- [EditorConfig](../tooling-editorconfig/SKILL.md) owns editor formatting;
  [pre-commit](../tooling-pre-commit/SKILL.md) owns hook configuration and opt-in installation.
  Do not duplicate their policies or install hooks during alignment.

## Resource Loading

| When | Read |
| --- | --- |
| Creating or refreshing an ignore file | [Upstream baseline and custom rules](references/git-file-policy.md#ignore-baseline-and-custom-rules) |
| Changing attributes or investigating line-ending drift | [Attributes](references/git-file-policy.md#attributes) |
| Considering additional Git files | [Optional Git files](references/git-file-policy.md#optional-git-files) |
| Any alignment, especially a fleet run | [Migration and verification](references/git-file-policy.md#migration-and-verification) |

## Workflow

1. **Establish mode and scope.** Identify approved roots, existing Git files, nested ignore rules,
   tracking and staged state. Audit first; record deliberate repository deviations separately.
2. **Resolve one current upstream baseline.** Use the latest VisualStudio template as the shared
   default, including mixed-stack and non-.NET repositories unless an explicit deviation applies.
   Resolve and record its upstream commit; reuse that exact snapshot throughout an approved batch.
   A short handwritten substitute is not the baseline.
3. **Reconcile rather than replace custom behavior.** Follow the reference to preserve upstream
   content, collect local additions and exceptions into the final `#Custom` section, and identify
   new upstream patterns that would hide source, fixtures or required configuration.
4. **Align attributes and only necessary metadata.** Apply the reference's Git-native patterns and
   preserve existing LFS, binary, diff and packaging behavior. Do not create speculative metadata,
   change global settings, or perform blanket renormalization.
5. **Verify and report before expansion.** Follow the migration acceptance checks. For a fleet,
   validate a representative pilot before continuing within the approved scope. Report each
   repository's baseline revision, custom rules, deliberate deviations, checks and blockers.
   Never label a repository standardized when preservation or verification remains unresolved.

## Maintaining This Skill

- Upstream VisualStudio template changes, source availability and commit-resolution behavior.
- Git ignore and attributes matching, normalization, archive behavior and LFS compatibility.
- Bootstrap and local-override routing: keep tracked-file policy here and link rather than copy it.
- Fleet migration evidence, especially broad upstream ignores that conflict with tracked inputs.
