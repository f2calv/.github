---
name: docs-mkdocs
description: 'Create, extend and audit MkDocs documentation on GitHub Pages for public repositories. Use when adding mkdocs.yml or docs.yml, publishing existing Markdown, enabling Pages, or preserving catalogs and Helm chart feeds alongside documentation. Repository settings belong to github-repository-baseline; shared CI belongs to github-actions-workflows.'
argument-hint: 'mode={create|update|audit} [repository=path]'
---

# MkDocs Documentation

Publish browsable, searchable documentation from canonical Markdown without breaking other
consumers of the repository's GitHub Pages site.

## Boundaries

* Scope automatic publication to public repositories. Private repository visibility does not prove
  a Pages site is private; never publish private material or change visibility as a workaround.
* Obtain approval before changing remote Pages settings, dispatching publication, or creating and
  merging a pull request. A local documentation build does not authorize any of those operations.
* Use the [repository baseline](../github-repository-baseline/SKILL.md) for settings ownership and
  the [Actions workflow skill](../github-actions-workflows/SKILL.md) for shared CI. If the baseline
  does not support Pages, report that gap rather than pretending its audit covers the setting.
* Keep Pages opt-in per repository; an omitted policy setting leaves existing hosting unmanaged.
  Do not enable documentation across an account merely because its repositories are public.
* The [README skill](../docs-readme/SKILL.md) owns README content. Render existing instructions,
  skills, references and guides without keeping a second hand-maintained copy of them.

## Resource Loading

| When | Read |
| --- | --- |
| Every create/update/audit | [Hosting and consumer inventory](references/pages-publication.md#1-inventory-hosting-and-consumers) |
| Establishing or changing output ownership | [Shared-site contract](references/pages-publication.md#2-agree-the-shared-site-contract), including replacement and hand-off rules |
| Configuring MkDocs or generated navigation | [Build configuration](references/pages-publication.md#3-configure-the-documentation-build) |
| Wiring CI or Pages deployment | [Validation/publication workflow](references/pages-publication.md#4-wire-validation-and-publication) |
| Building, packaging or verifying publication | [Pilot validation](references/pages-publication.md#5-validate-a-pilot-before-generalizing) |

Use `create` for a new documentation setup, `update` for an existing setup, and `audit` to report
evidence and gaps without changing files or publication settings.

## Workflow

1. **Inventory hosting and consumers.** Follow reference step 1 before interpreting absent
   configuration as absent hosting. Read actual Pages settings, publishing workflows and URL
   contracts; identify planned consumers without inventing feeds or granting publication consent.
2. **Agree the shared-site contract.** Follow step 2 before changing publishing ownership.
   A deployment replaces the site rather than merging with its prior payload. Preserve protected
   URLs and authoritative producer contracts through one coordinated complete-site publication,
   collision checks and an agreed hand-off/rollback.
3. **Configure a reproducible documentation build.** Follow step 3 for locked Python dependencies,
   audience navigation, project-site paths, Mermaid and canonical inputs. Enumerate reviewed tracked
   sources, preserve/transform links deliberately and keep private or ignored material out of output.
4. **Wire validation and trusted publication.** Follow step 4's shared-workflow, packaging, event,
   permission and concurrency rules. PR builds remain read-only; publication is separately approved
   and does not force package releases or bypass catalog/feed generation authority.
5. **Validate a pilot before generalizing.** Load step 5 for the strict clean build, fresh-output
   caveat, representative browser inspection and complete-artifact coexistence checks.
   Verify both documentation-only and machine-output-only updates preserve the other consumers.
   Keep local build, hosted CI and approved live-deployment evidence separate.

## Completion Report

List source files and workflows changed, Pages setting ownership, protected URL contracts, checks
performed, and any unverified publication or coexistence requirement. Record deliberate future
work on its owning declaration instead of inventing a second state file. Do not claim Pages is
enabled, a feed exists, or publication succeeded solely because configuration files were added.

## Maintaining This Skill

* MkDocs, theme and plugin compatibility, dependency-lock tooling and Mermaid rendering.
* Official Pages actions, permissions, environment protection and deployment replacement behavior.
* Project-site URL handling, generated navigation and canonical Markdown link transformation.
* Shared workflow inputs and the baseline's optional Pages settings contract.
* Catalog/feed schemas, stable public paths, collision checks and publisher hand-offs.
