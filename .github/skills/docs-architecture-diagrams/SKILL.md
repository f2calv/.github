---
name: docs-architecture-diagrams
description: 'Create, update, audit and explain Mermaid architecture diagrams that zoom from a black-box system context through containers to components, plus sequence, activity/flow, state and dependency-graph views. Use to understand an unfamiliar or convoluted codebase top-down, to decide which diagrams belong in a README versus a docs/ drilldown, to build a component-to-code map that guides refactoring, or to choose diagram types, headings, shapes and styling.'
argument-hint: 'mode={create|update|audit|explain} [scope=repository|container|project] [path=...]'
---

# Architecture Diagrams

Explain a system from the outside in. Each view answers one question at one level of zoom, and
names the same elements the same way at every level, so a reader can descend from "what does
this system do for whom" to "which folder implements that responsibility" without reading code.

The zoom levels follow the [C4 model](https://c4model.com/): System Context, Containers and
Components. Class-level diagrams are deliberately excluded from maintained documentation; they
change with every refactoring and obscure the structure the higher views exist to reveal. A
component view names the interfaces a component provides and requires, never its classes.

## Scope and Authorities

| Concern | Authority |
| --- | --- |
| View selection, README versus drilldown placement, workflow and code map | This skill |
| Keeping diagrams synchronized with code during any change | [Mermaid instructions](../../instructions/markdown.mermaid.instructions.md) |
| Markdown structure, README content boundaries and linting | [Markdown instructions](../../instructions/markdown.instructions.md) |
| README section selection around a diagram | [README authoring](../docs-readme/SKILL.md) |
| Assessing architecture smells and planning a realignment | [Architecture review](../patterns-architecture-review/SKILL.md) |
| Recording a proposed target architecture | [ADR authoring](../docs-adr/SKILL.md) |
| Domain-specific diagram conventions | The domain's own instructions or skill, such as GitOps, Helm or Terraform |

## Modes

| Mode | Outcome |
| --- | --- |
| `create` | Write the missing views for the requested scope from verified source evidence |
| `update` | Re-derive existing views after a change and correct drift in diagrams and the code map |
| `audit` | Report missing, stale, misplaced or inconsistent diagrams without editing |
| `explain` | Build the views as a read-only deep dive into an unfamiliar codebase; write them to the session workspace unless the user asks for repository files |

`explain` is the onboarding mode. Use it when a team has inherited or grown a system whose
structure is not evident from a quick read. Deliver the views in order, pausing after the
System Context and Containers so the user can correct boundaries before components are drawn.

## Resource Loading

| When | Read |
| --- | --- |
| Choosing views or destinations | [View set and placement](references/placement-and-workflow.md#the-view-set) |
| Deriving any maintained view | [Detailed workflow](references/placement-and-workflow.md#workflow), including evidence, code map and reporting |
| Drawing a selected view | [View catalogue](references/views.md): its question, Mermaid type, rules and template |
| Writing or rendering Mermaid | [Mermaid conventions](references/mermaid-conventions.md): syntax, shapes, styling, headings and rendering limits |

## Workflow

1. **Establish scope and placement before drawing.** Load the view-set/placement tables and
   detailed step 1. Review every existing diagram's claims and location; correct or relocate an
   existing view rather than introducing a duplicate.
2. **Gather source evidence.** Follow detailed step 2 for actors, runtime units, component
   boundaries, ports and scenarios. Prose and existing diagrams are leads, not proof.
3. **Draw top-down.** Follow detailed step 3 and the selected view's catalogue entry.
   Keep names/identifiers/styles consistent across zoom levels, each element owned at the level
   above, and dynamic views limited to behavior a static view cannot convey.
4. **Build the code map.** Apply detailed step 4 beside the components view so responsibilities,
   locations and provided/required ports remain actionable. Code realignment belongs to the
   architecture review skill, not an unrequested drawing operation.
5. **Verify every claim and render when possible.** Complete detailed step 5 and the conventions'
   rendering checks. Remove unsupported elements and disclose unverified rendering.
6. **Report views, evidence and architecture signals.** Follow detailed step 6's exact reporting
   contract, including at most five evidenced signals or “no notable signals” for create/update/
   explain. Signals do not authorize code changes.

## Maintaining This Skill

- Mermaid releases and the version GitHub renders: recheck experimental diagram types, such as the
  native C4 and architecture diagrams, before recommending them over `flowchart`.
- GitHub, VS Code and package-registry Mermaid rendering support, including dark-mode contrast.
- The Mermaid CLI package name, invocation and browser download behavior used for render checks.
- The C4 model's level definitions and terminology.
