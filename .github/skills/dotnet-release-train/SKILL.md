---
name: dotnet-release-train
description: 'Update, validate, release, and propagate NuGet packages through dependent .NET repositories. Use for dependency sweeps and chained releases, from CI tooling and Helm charts through the base library and its consumers, and user-approved clean-semver Kubernetes rollouts through GitHub workflows.'
argument-hint: '[start={tooling|<first-producer>}] [packages={all|internal}]'
---

# .NET Release Train

Before running bundled PowerShell scripts, follow the [runtime preflight](../skill-library/references/powershell-runtime.md).

Move across .NET repositories in package order. Finish and publish each producer before
updating its consumers. Use the repositories' existing branches, workflows, package holds, and
release conventions rather than maintaining a separate release state machine.

## Upfront Decisions

Before changing repositories or publishing, inspect the package graph, latest releases, pending
changes and existing approvals across the requested train. Complete the
[upfront agreement](references/release-decisions-and-rollouts.md#upfront-agreement): batch foreseeable
questions and offer interactive or explicitly approved unattended execution. Reuse existing
answers; unattended mode never expands permission or waives required gates.

## Workflow

1. **Order the actual producers and consumers.** Apply the
   [repository-order procedure](references/repository-release-cycle.md#repository-order), including
   tooling waves, bundled chart dependencies and the final customization-repository merge.
2. **Complete one repository's release cycle.** Follow
   [Repeat For Each Repository](references/repository-release-cycle.md#repeat-for-each-repository)
   for inspection, package updates, approved Debug/Release validation, README review, pull-request
   handling, current-head merge gates and post-merge artifact verification.
3. **Resolve decisions through the existing authority.** Use
   [preparation, documentation and publication checks](references/release-decisions-and-rollouts.md)
   for missing Release references, first-time publishing, version decisions and workload rollout
   authorization. The [producer/consumer example](examples/producer-consumer.md) is a synthetic
   laboratory, not publication permission.
4. **Propagate only verified releases.** Continue the same cycle in direct consumers, then the
   remaining dependency waves. Use the practical verification rules below when a local mirror lags.
5. **Report or resume from current evidence.** Follow the interruption rules below; keep the
   [real-world example](references/real-world-example.md) illustrative rather than a fixed graph.

## Unpushed Attribution Cleanup

Before every authorized push, including on resume, run the
[repository-privacy attribution cleanup](../repository-privacy/SKILL.md#step-6--strip-agent-attribution-before-pushing)
in each train repository and report the lines removed per repository, or that none were found.
It authorizes only local rewrites of unpushed commits: never a push, a timestamp change or a
published-history rewrite. Stop the train if it fails.

## Interruptions And Resume

- Do not maintain a checkpoint schema, stage names, plan fingerprints, or a parallel source of truth.
- When interrupted, report only:
  - the last repository merged and released;
  - the package IDs and versions confirmed on NuGet;
  - the repository currently being updated;
  - the next direct consumer.
- On resume, inspect Git, GitHub, releases, and NuGet again. Trust current remote evidence rather than
  stale notes from the earlier session.
- Stop the chain when an upstream package is not published, a required check fails, a merge conflict
  needs judgment, or the user changes scope. Continue from that repository after the blocker is
  resolved.
- Bound delegated work to its repository and final handoff or an explicit parent recipient; do not
  broadcast to unrelated completed agents and revive stale claims. If a delegate cannot collect a
  required approval, return the exact proposed operation and evidence for the parent to obtain it,
  then resume the same delegate within that approval.

## Practical Rules

- Verified publication unlocks consumers; passing Debug builds with project references does not
  prove their Release package graph.
- A successful package push is not proof that NuGet clients can restore it. Verify exact released
  package IDs and versions through restores. When a local mirror lags, prepare the consumer with
  those exact pins and use its public GitHub workflow's Release restore, build and tests as the
  verification gate for the packages it consumes. Do not wait for the local mirror, downgrade pins
  or claim a local pass; block the consumer's merge if its current-head public checks fail.
- Availability polling retries network failures and request timeouts within its deadline, without
  treating them as successful checks. Permanent HTTP and unexpected failures stop verification.
- The availability helpers support public nuget.org only; authenticated feeds need a separate
  credential-safe implementation. Never put a NuGet API key in source, configuration or logs.
- Use `--skip-duplicate` only to make an idempotent publication retry safe; it never permits
  rebuilding or replacing an immutable published version.
- Keep each repository's package holds in its own instructions; do not duplicate them here.
- Do not mix deployment or live-cluster debugging into the release train unless the user asks for it.
- Keep status updates short: current repository, latest verified package version, blocker, next
  repository.

## Maintaining This Skill

- Upfront decision coverage, unattended authorization boundaries and resume behaviour when a train
  encounters a new prerequisite or a repeated approval question.
- Repository order and package levels when a repository gains, loses or moves packages, in both the
  generic waves and the real-world example.
- Release-run, tag and NuGet verification commands, and the ruleset behaviours that block merges.
- Downstream README caveats to remove once the release they wait for lands.
- Keep the worked example's reference conditions, central package versions and availability-helper
  invocation aligned; validate with isolated local feeds without querying synthetic IDs remotely.
