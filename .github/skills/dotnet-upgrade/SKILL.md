---
name: dotnet-upgrade
description: 'Assess and upgrade .NET major versions, starting with .NET 10 to 11 and evolving for .NET 12 onward. Use for SDK, target-framework and NuGet bumps, release-note analysis, breaking changes, deprecated APIs, and codebase-specific C# convention, runtime and performance opportunities beyond version replacement.'
argument-hint: '[target major] [audit|upgrade]'
---

# .NET Upgrade

Upgrade the platform and identify worthwhile improvements it unlocks. A successful upgrade is not
just a passing build or a list of package bumps: it includes an evidence-backed assessment of new
features, obsolete APIs and behavior changes in the actual codebase.

## Scope and Authorities

- `audit` is read-only: report the proposed migration, opportunities and blockers.
- `upgrade` implements platform/package changes and required compatibility fixes. Ask before
  implementing optional modernizations; an audit or upgrade request does not approve them all.
- Use explicit repositories or the current repository, not every sibling checkout. Confirm an
  ambiguous target or fleet scope. With no target specified, propose the latest GA release.
- Read the repository notes and shared .NET, C#, NuGet, configuration and testing instructions
  applicable to the files in scope. Preserve package holds, supported consumers and unrelated edits.
- Use `dotnet-release-train` for producer ordering, publication and consumer propagation;
  `containers-images`, `containers-devcontainer` and `containers-workflows` for their respective surfaces;
  `dotnet-test-platform` for runner changes; `dotnet-blazor` and `dotnet-webapi` for frontend/API
  migrations; `dotnet-efcore` for provider/model/query and schema migrations;
  [dotnet-aot](../dotnet-aot/SKILL.md) for Native AOT readiness and adoption; and
  `dotnet-performance` for measured hot-path changes. Reuse these authorities
  rather than reimplementing their procedures here.
- Ask before builds and tests, stating the intended scope and external prerequisites. Do not
  install SDKs/workloads, deploy, publish, commit or push without the applicable authorization.

## Release References

Load only the references for the releases being crossed. They are research entry points, not a
frozen feature catalogue or permission to enable experimental features.

| Target | Highlights and official sources | Reference status |
| --- | --- | --- |
| .NET 10, including retained library targets | [C# 14 and .NET 10 assessment](./references/net10.md) | Stable baseline; recheck servicing and workload support |
| .NET 11 from .NET 10 | [Runtime, C# 15, libraries, web, EF and migration watchlist](./references/net11.md) | Released STS; release status and C# feature status rechecked 2026-12-10 |

For a skipped major, review every intervening release's breaking changes and deprecations. If a
target has no reference yet, research it using the procedure below, then add a concise version
reference in this central skill during an authorized upgrade, not a speculative feature list.

## Workflow

1. **Review the customizations alongside the application.** Apply the mandatory
   [customization review](references/upgrade-workflow.md#customization-review-is-part-of-every-upgrade),
   including central authorities, local overrides and affected examples/templates/scripts.
2. **Establish the real baseline.** Complete the
   [project, deployment and consumer inventory](references/upgrade-workflow.md#1-establish-the-baseline).
3. **Research the target from current primary sources.** Use the
   [release research procedure](references/upgrade-workflow.md#2-research-the-target-not-just-its-version-number)
   and only the release references needed for the crossed versions.
4. **Obtain a codebase-specific decision.** Present the
   [decision brief](references/upgrade-workflow.md#3-present-a-codebase-specific-decision-brief)
   before implementation. The [worked assessment](examples/release-assessment.md) demonstrates
   evidence, opportunity ranking and explicit user choices without claiming an executed upgrade.
5. **Implement only the approved change.** Follow
   [approved implementation](references/upgrade-workflow.md#4-apply-the-approved-upgrade) and the
   [library targeting matrix](references/library-targeting.md), including conditional compatibility.
6. **Verify and report the actual outcome.** Use the
   [validation and reporting gates](references/upgrade-workflow.md#5-validate-the-outcome) to separate
   source changes, behavior, performance and deployment evidence.

## Maintaining This Skill

- At each major release (.NET 12 and onward), add one short `references/net<major>.md` and a row
  above, using verified official sources. Record the checked date and release status, selected
  high-value features with codebase search cues, and notable obsoletions/breaks with replacements.
  Retain prior references while they are needed for supported or skipped-major upgrade paths.
- When a release reaches GA, replace prerelease status and future-release gates across the owning
  reference, entry point and affected examples/container guidance. Verify support dates separately
  from feature-level previews; update existing text instead of appending contradictory notes.
- Recheck retirement dates and the library/language matrix before dropping TFMs; retain .NET 10
  guidance and managed container coverage while they remain supported.
- Reassess the customization-review inventory when new .NET domains/skills are added, and ensure
  release-specific guidance updates reach the relevant instructions, examples and templates.
- Refresh references when servicing releases change compatibility, provider/tool support catches
  up, support policy changes, or official documentation moves. Reverify on every use regardless
  of the recorded date; never infer .NET 12 features or URLs from .NET 11.
- Keep the workflow version-neutral and references concise. Amend existing highlights rather than
  accumulating copied release notes, benchmark claims or a second package/container/test workflow.
- Refresh the worked assessment when release status, API guidance or repository validation
  conventions change; keep its hypothetical results distinct from executed evidence.
