---
name: docs-readme
description: 'Create, write, restructure, update and audit README.md files across simple and multi-project repositories. Use for public or private applications, CLIs, .NET and NuGet libraries, GitHub Marketplace Actions, reusable workflows, Helm charts, Terraform modules, badges, SonarQube coverage and README consistency.'
argument-hint: 'mode={create|update|audit} [scope=repository|project|workspace] [path=...]'
---

# README Authoring

Write consumer-focused READMEs from implementation evidence, using a conditional master template
rather than imposing the same outline on every repository.

## Authorities and Boundaries

Read these shared instructions before authoring:

- [Markdown conventions](../../instructions/markdown.instructions.md) and
  [README instructions](../../instructions/markdown.readme.instructions.md): structure, content
  boundaries, accessibility, generated reference and linting.
- [Architecture diagrams](../docs-architecture-diagrams/SKILL.md): which diagrams belong in a
  README versus a `docs/` drilldown, diagram types, headings and styling. The
  [Mermaid instructions](../../instructions/markdown.mermaid.instructions.md) keep them synchronized.
- The target repository's instructions and applicable domain instructions.

Do not commit, push, publish packages, execute examples or run tests without the applicable
authorization. Documentation work does not authorize deployment or live infrastructure changes.

## Modes

| Mode | Outcome |
| --- | --- |
| `create` | Write missing READMEs for the requested delivery units from verified evidence. |
| `update` | Improve existing READMEs, preserving accurate useful content and generated blocks. |
| `audit` | Make no edits; report concrete findings, evidence and validation gaps. |

## Resource Loading

| When | Read |
| --- | --- |
| Every requested batch | [Authoring workflow](references/authoring-workflow.md), loading each numbered stage before doing it |
| Selecting sections | [Master template](assets/readme-template.md), an annotated authoring aid, not a document to copy unchanged |
| Public primary README or any badges | [Discoverability and badges](references/discoverability-and-badges.md) |
| Comparing a completed outline with source | [Completed README examples](examples/completed-readmes.md) |
| Shared instructions do not settle a decision | [External best-practice sources](references/external-best-practice.md) |

Keep documentation rules in their owning instructions; improve this skill for procedural gaps and
the template for section-selection gaps. The completed examples demonstrate deliberate omissions
as well as complete usage, output and permission contracts.

## Workflow

1. **Establish the batch.** Follow [stage 1](references/authoring-workflow.md#1-establish-the-batch)
   to resolve explicit/workspace scope, visibility, existing changes and delivery-unit coverage.
   Work in repository-sized batches rather than silently dropping remaining repositories.
2. **Gather implementation evidence.** Follow
   [stage 2](references/authoring-workflow.md#2-gather-evidence) for the delivery-unit evidence
   matrix and source-tracing checks. Establish implemented behavior, publication and consumer
   prerequisites independently; declarations and build definitions are not proof of working features.
3. **Select the outline.** Apply the master template through
   [stage 3](references/authoring-workflow.md#3-select-the-outline). Select for the delivery unit,
   reader and rendering destination; preserve generated reference and avoid copying deeper guides.
4. **Write and connect.** Follow [stage 4](references/authoring-workflow.md#4-write-and-connect)
   for the shortest useful usage path, configuration, badges, inheritance and coupled references.
   Keep current verified behavior separate from assumptions and unvalidated execution.
5. **Verify and iterate.** Complete [stage 5](references/authoring-workflow.md#5-verify-and-iterate)
   for source consistency, paths/anchors, remote destinations, diagrams and configured Markdown
   validation. Report changed READMEs, exceptions, evidence, remaining coverage and blocked checks.

## Maintaining This Skill

- README section conventions, badge sources and SonarQube coverage badges.
- External best-practice sources when they change.
- Keep the completed examples synchronized with their actual source and validation; never copy
  their synthetic identities or infer publication/remote execution from local fixture results.
