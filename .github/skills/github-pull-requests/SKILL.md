---
name: github-pull-requests
description: 'Use when creating, updating, reviewing or merging GitHub pull requests, writing PR descriptions from the full branch diff, folding Dependabot updates or checking code scanning and SonarQube gates.'
argument-hint: 'mode={create|update|review|merge} [repository=owner/name]'
---

# GitHub Pull Requests

The always-on GitHub instructions own branch
naming, the local-review default, cross-visibility linking and release tags; the workflow
instructions own commit, push and merge-method switches. This skill does not grant extra Git or
GitHub permission.

## Prerequisites

- Resolve the repository, its visibility and the authenticated GitHub login dynamically; never
  hardcode a username.
- For a public repository, apply the `repository-privacy` skill before publishing any title, body,
  label, comment or review.

## Templates

Resolve the local Markdown template first, otherwise use the public account-level `.github`
template. Fill it explicitly for CLI and API submissions. Keep every `##` section in order
and tick only true checklist items. Put validation, compatibility notes and Dependabot
folding under the template's sections rather than adding parallel headings.

See the [submission guide](examples/completed-submission.md) and synthetic
[PR draft](examples/pull-request.md) for evidence and unchecked publication gates.

## Create a Pull Request

1. Inspect open Dependabot pull requests. Fold a pending patch or minor update into the branch when
   it is small, compatible and safe to validate in the same pull request, then document and close the
   superseded Dependabot pull request. Keep major migrations, documented holds, incompatible updates
   and changes needing independent risk review separate.
   Immediately before closure, refresh the bot pull request's head SHA and residual diff against the
   merged default branch. A bot can retarget the same pull request number to a new update; retain any
   unincorporated change rather than relying on the earlier number, title or diff.
2. Generate the title and description from every change in the branch compared with its resolved base,
   not only the latest commit or the working tree, filling the pull-request template (see
   [Templates](#templates)). Include validation, compatibility notes and operational follow-up, and
   mention small unrelated tweaks carried on the branch.
3. Link an existing relevant issue with the same visibility. Never create an issue solely to satisfy
   a pull-request template; write "None" and the reason under Related Issue instead.
   Use a closing keyword only when every [acceptance criterion](../github-issues/references/issue-contract.md#acceptance-criteria)
   is proven; otherwise reference the issue and list what is missing.
4. Apply every accurate label from the repository's available labels and assign the authenticated
   user.
5. Verify the base branch, head branch, labels and assignee after creation.

## Update a Pull Request

After pushing more commits to a branch with an open pull request, regenerate the title and
description from the complete branch diff against its base. Add every new scope, validation result,
compatibility note and follow-up, and remove claims made obsolete by later commits.

## Security and Quality Gates

After creating a pull request, and again before merging it:

1. Inspect the current-head GitHub Advanced Security and code-scanning alerts and the SonarQube
   pull-request analysis. Tools may report against `refs/pull/<n>/merge` or `refs/pull/<n>/head`.
   Inspect alert instances and correlate their refs and commit SHAs with the current pull request;
   an empty query for one ref is not evidence that no findings exist. A code-scanning annotation also
   opens a review thread, which blocks merge when the ruleset requires resolved threads.
2. Resolve every open critical or high finding (SonarQube `BLOCKER`/`HIGH`, or the equivalent GitHub
   severity), plus any lower-severity finding that fails a required check or Quality Gate.
   For a verified false positive, record a code-specific rationale within GitHub's 280-character
   dismissal-comment limit and resolve only the matching review thread. Verify the source tool's
   disposition as well as its GitHub mirror; synchronization is not proof that the Quality Gate has
   been recalculated. When a documented code-level suppression is appropriate, qualify the exact
   rule and explain the real trust boundary; preserve legitimate caller-input contracts and never
   use a blanket exclusion to satisfy a gate.
3. Re-run affected analysis on the unchanged head when supported. Automatic default CodeQL exposes
   language checks and source analyses rather than necessarily a PR-only aggregate; dynamic default
   runs cannot be retried like authored workflows. Verify current unchanged-head source analyses and
   code-specific disposition instead of inventing a rerun or aggregate. A result from a superseded
   commit is not evidence for the current pull request.
4. Treat a missing expected build, test or SonarQube check as a coverage gap, not a pass. Apply the
   [GitHub merge gates and analysis-capability boundary](../../instructions/github.instructions.md):
   require current-head checks and supported PR analysis; report an edition/visibility limitation
   explicitly rather than treating unavailable analysis as either a passing gate or an executable check.

## Merge

1. Re-check Dependabot folding, the security and quality gates, and every required check on the
   current head.
2. Merge only with the user's authorization, using the merge method and local synchronization rules
   in the [GitHub instructions](../../instructions/github.instructions.md#merging):
   `gh pr merge <number> --merge`. Confirm the pull request reports `MERGED` before switching to and
   fast-forwarding the local default branch, then delete the feature branch.
3. Verify the merge commit on the default branch and any release tag the default-branch CI produces.

## Reporting

Report the issue or pull request URL, applied type, labels and assignee, gate results on the
current head, folded or closed Dependabot pull requests, and any check still pending or not run.

## Maintaining This Skill

- `gh` and GitHub API commands, including which refs code scanning and checks report against.
- Ruleset behaviours that block merges, such as required review threads and up-to-date branches.
- Keep example headings and checklist wording aligned with the effective PR template; never promote
  synthetic evidence or unchecked submission requirements into claims about a real issue or PR.
