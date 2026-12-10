---
name: tooling-rest-client
description: 'Create, migrate, audit, and maintain VS Code REST Client .http and .rest files, including requests-folder layout, dotenv secrets, authentication, examples, references, and editor support. Use when adding or changing .http request files.'
argument-hint: 'mode={add|update|migrate|audit} [scope=repository-or-workspace]'
compatibility: 'Requires VS Code with humao.rest-client to execute requests. Authoring and static validation are cross-platform.'
---

# REST Client Requests

## Overview

Maintain executable API examples for the Huachao Mao VS Code REST Client without leaking credentials
or scattering request files through source projects. Keep request collections discoverable under the
repository-root `requests/` directory and make each file safe to commit.

## Prerequisites

* Read the target repository's instructions and confidentiality rules before editing.
* Use `git mv` when relocating tracked request files so history remains visible.
* Install `humao.rest-client` in both `.vscode/extensions.json` and the Dev Container extension list
  when the repository has a Dev Container.
* Never execute a request without explicit approval. Requests can mutate remote systems.

## Modes

| Mode | Contract |
| --- | --- |
| `add` | Create a request collection and its required variable documentation |
| `update` | Preserve behavior while changing requests, variables, or authentication |
| `migrate` | Move request files to the standard layout and update every reference |
| `audit` | Make no edits; report layout, secret, reference, and editor-support findings |

## Resource Loading

| When | Read |
| --- | --- |
| Adding or auditing collections | [Repository layout](references/collections-and-migration.md#repository-layout) and [request file conventions](references/collections-and-migration.md#request-file-conventions) |
| Choosing values, authentication or dotenv keys | [Variables and secrets](references/collections-and-migration.md#variables-and-secrets) and [dotenv files](references/collections-and-migration.md#dotenv-files) |
| Creating a collection | [Request template](assets/request.http) and [dotenv example template](assets/.env.example) |
| Combining reads and mutations | [Read-and-mutate example](examples/read-and-mutate.md) and its paired collection assets |
| Moving existing requests | [Migration workflow](references/collections-and-migration.md#migration-workflow) |
| Finishing or troubleshooting | [Validation](references/collections-and-migration.md#validation), troubleshooting and extension references |

## Workflow

1. **Inventory before editing.** Resolve the repository/workspace and mode, then inspect tracked
   request files, referenced dotenv keys, fixtures, includes, documentation and editor support.
   For a migration, follow its inventory/collision checks before moving anything.
2. **Choose layout and classify values.** Load the layout, variable and dotenv sections.
   Keep one flat root collection directory and colocated ignored secrets; track only synthetic
   example values and harmless request options. Preserve tool-required location exceptions.
3. **Author or migrate against actual contracts.** Apply request conventions and selected assets;
   for relocation, complete the migration sequence with history-preserving moves and every coupled
   reference. Validate routes, binding/domain constraints and authentication destinations rather
   than assuming a placeholder or parseable payload is runnable.
4. **Make side effects explicit.** Apply the request conventions' descriptive mutation-note and
   authentication rules, including side-effecting GETs and uncertain-outcome retries.
   Static examples and named requests do not authorize execution or establish server behavior.
5. **Validate statically, then report.** Complete every validation check: folder exceptions,
   ignored `.env`, exact example-key coverage, privacy, fixture paths, old references and editor
   recommendations. Identify edited collections, preserved behavior and remaining static/live
   gaps; sending any request still requires its own explicit approval.

## Maintaining This Skill

* REST Client variable, dotenv and authentication syntax as the extension changes.
* Requests-folder layout conventions corrected during a migration.
* Keep named collection requests, mutation notes and dotenv keys synchronized; static validation
  does not authorize request execution or establish live response behavior.
