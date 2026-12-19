---
name: repository-privacy
description: 'Check that a commit, issue, pull request, review, release note or generated documentation is safe to publish: PII, confidential package feeds, owner-specific references, placeholders, the public/private boundary and attribution in unpushed commits. Use before committing, pushing or posting GitHub content.'
compatibility: 'The scripts require PowerShell 7.6 and git. Run them against the repository being checked with -RepoRoot.'
---

# Repository Privacy

Before running bundled PowerShell scripts, follow the [runtime preflight](../skill-library/references/powershell-runtime.md).

## Overview

A mixed estate of public and private repositories leaks in predictable ways: a real hostname in an
example, a private repository name in a commit message, a cross-reference from a public issue to a
private one. Each looks harmless alone. Together they disclose the shape of a private system.

This skill is the check to run before anything leaves a public repository.

## Step 1 — Establish Which Side Of The Boundary You Are On

```bash
gh repo view <owner>/<repo> --json visibility,isPrivate
```

- **Public repository** — everything below applies. Assume every tracked file, commit message, issue,
  pull request, review comment, release note and workflow annotation is world-readable forever.
- **Private repository** — real identifiers may be committed where the repository genuinely needs
  them, but they must never be copied outward. A private repository's contents are still confidential
  when quoted into a public one.

The boundary is per-repository, not per-workspace. A private repository open in the same editor
window is not a licence to reference it publicly.

## Step 2 — Scan For Leaked Values

Run the [scanner procedure](references/scanning.md) before committing. Seeded and user-profile findings block publication; review heuristic findings rather than suppressing them. Include untracked and generated publication files explicitly, and print counts only.

### Private Workstation Inputs

Keep confidential scan terms in memory and use the [private-input rules](references/scanning.md#private-workstation-inputs). Ordinary workstations need no private feed or runner.

### Shared Guidance Files

Also run the [specific-reference scan](references/scanning.md#shared-guidance-files) for reusable guidance. Resolve errors and review owner/public-library mentions; no private repository identity may be published.

## Step 3 — Check What The Scanner Cannot See

The scanner matches values. These leaks are structural, and need reading:

- **Private repository identity** — names, URLs, owner and repository coordinates, branch names,
  file paths, or anything that reveals a private repository exists.
- **Architecture and deployment detail** — internal service names, cluster topology, namespace
  layouts, deployed versions, environment identifiers.
- **Cross-references** — a public issue or pull request that links or refers to a private issue,
  including by number. Numbers leak too: "blocked by #412" invites the question, in which repository.
- **Third-party user data** — where the repository wraps an external service, its users' account
  identifiers, phone numbers, message content, file names or media metadata, including in test
  fixtures and CI output.
- **Commit messages and release notes** — as public as the code, and far easier to forget.

## Step 4 — Rewrite Rather Than Omit

Describe the relationship generically instead of dropping the context:

| Instead of | Write |
| --- | --- |
| A private repository by name | "a private GitOps repository", "an internal service" |
| "Blocked by `<private-repo>#412`" | "Blocked by an internal dependency" |
| A real tenant, subscription or object identifier | `00000000-0000-0000-0000-000000000000` |
| A real hostname or domain | `example.com` |
| A real address | A documentation-range address |
| A real account or phone number | An obviously synthetic placeholder |

Supply genuine coordinates through repository secrets, repository variables or caller-provided
inputs — never through committed text.

## Step 5 — Before Publishing

Re-read the exact text that will become public, not the change that prompted it: the title, the body,
the labels, the branch name and the commit messages being pushed. Branch names travel with a pull
request and are easy to overlook.

The default repository scan only sees tracked Git content; `-ScanFile` adds explicitly selected text
files. Separately inspect every proposed issue, pull-request,
review, release and workflow-dispatch title or body before sending it. Replace local absolute paths
rooted in an operating-system user profile with repository-relative paths or portable placeholders.
After creating or updating public metadata, retrieve it from the remote service and verify the
published text again; do not rely on the request payload or a cached local draft.

## Step 6 — Strip Agent Attribution Before Pushing

Before every push, inspect outgoing messages and follow the [attribution-removal procedure](references/commit-attribution.md). Rewrite only eligible unpushed commits, preserving trees and timestamps; never push as a side effect. Default-branch and published-history exceptions require the explicit handling in that reference.

## Notes

- A repository that has no gitignored local configuration produces no seeds, so the scan falls back to
  heuristics only. That is a weaker check, not a clean bill of health.
- A private repository does not need routine scanning, but still must not accumulate credentials.
  Secrets belong in a secret store regardless of repository visibility.
- Add `pii-report*.csv` to the scanned repository's `.gitignore`; the report contains the extracted
  values by design.

## Maintaining This Skill

- Scanner patterns, and each newly found leak category the scanner cannot see (Step 3).
- Optional private feed terms, generated-file coverage and redacted reporting; retain regression
  coverage for ordinary workstations without confidential package configuration.
- Example-wording and collision heuristics in `Find-SpecificReferences.ps1` when a review item proves
  a false positive or a real reference slips through.
- Attribution line patterns as harnesses and extensions change how they credit agents (Step 6).
