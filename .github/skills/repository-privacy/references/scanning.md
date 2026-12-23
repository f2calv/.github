# Privacy Scanner Operation

Read before running value or specific-reference scans, including untracked publication artifacts.

## Step 2 — Scan For Leaked Values

Run the scanner against the repository before committing:

```powershell
pwsh ./.github/skills/repository-privacy/scripts/Find-Pii.ps1 -RepoRoot <path-to-repo>
pwsh ./.github/skills/repository-privacy/scripts/Find-Pii.ps1 -RepoRoot <path-to-repo> -FailOnFind      # gate a commit
pwsh ./.github/skills/repository-privacy/scripts/Find-Pii.ps1 -RepoRoot <path-to-repo> -IncludeHistory  # audit past commits
```

It works two ways: it reads the repository's gitignored local configuration to learn the *real*
values and searches for those exact strings, and it applies always-on patterns for PII shapes. The
first kind of hit is decisive; the second needs judgement.

- **High-confidence hits are blocking.** This includes values seeded from local configuration and
  machine-specific user-profile paths detected without a seed.
- Known generic container accounts are excluded only in YAML `mountPath` values; host paths and
  other usernames remain detectable. Explicit private terms still take precedence.
- Build synthetic user-profile paths from separate string parts in scanner tests so the repository
  scan does not flag its own fixtures; do not allowlist real profile paths.
- **Heuristic hits need review.** A mandated placeholder such as a documentation IP address or an
  example phone number will match the shape while being entirely correct. Confirm it is a placeholder
  rather than silencing the rule.
- A shared public identity-provider hostname is not a private domain merely because local settings
  use it. If seed extraction misclassifies one, verify the public authority and update the scanner's
  existing public-domain list with regression coverage; tenant/account identifiers must remain
  detectable. Never bypass a seeded finding without resolving its classification.
- `-IncludeHistory` is the only way to find a value that was committed and later deleted. Removing it
  from the working tree does not remove it from the history a clone carries.

### Private Workstation Inputs

Private package-source endpoints, organization-specific feed paths, machine-local overlays and
workstation guidance are confidential even when they contain no credentials. Never copy them into
public instructions, examples, fixtures, build logs, workflow annotations or publication metadata.

- Ordinary workstations need no private feed configuration: `-PrivateTerm` and `-ScanFile` default
  to empty arrays. Never require a corporate skill, private runner, package feed or installation to
  run the scanner. Missing default local configuration files remain optional.
- When confidential workstation inputs exist, read only reviewed ignored local guidance or settings
  and pass selected exact hosts, paths or identifiers through `Invoke-PiiScan -PrivateTerm` in memory.
  Do not put real terms in command history, a tracked denylist or shared guidance. Supply the same
  terms when scanning another repository; the scanner does not discover unrelated local guidance.
- Explicit terms bypass public-domain and placeholder allowlists. Select the private host or feed
  path, not an entire public vendor domain; public documentation and ordinary package sources must
  remain usable. Include both the private URL and identifying host/path fragments when relevant.
- Console summaries show counts only. Returned `Seeds`, `Findings`, `Value` and `Text`, and optional
  CSV reports, still contain confidential data: inspect locally, never echo the full result or
  attach it to a public report.
- When calling `Invoke-PiiScan` programmatically after dot-sourcing, explicitly forward the
  script's default `SeedFile` array; do not omit required seeds or print the returned sensitive object.
- Secret-scanning API responses can include secret values. Project only safe alert metadata with
  `gh --jq` before capturing or displaying the response; filtering a saved raw response is too late.

For an untracked draft or generated text artifact, supply its explicit path through `-ScanFile`.
Enumerate the reviewed final publication files, including rendered HTML, search indexes and text
assets, rather than claiming that a Git-only scan covers them. Missing selected files fail the scan.
Generate documentation from tracked, reviewed public inputs, not every file in the checkout;
ignored guidance and private package-source overlays must never become pages or downloadable assets.

### Shared Guidance Files

Instructions, skills, prompts and agents meant for reuse must also stay free of the owner's
specific repositories, author name and circumstances. Scan them separately; the scanner seeds itself
from the owner's GitHub repositories through `gh`, so it holds no private value:

```powershell
& ./.github/skills/repository-privacy/scripts/Find-SpecificReferences.ps1 -RepoRoot <path-to-repo>
& ./.github/skills/repository-privacy/scripts/Find-SpecificReferences.ps1 -RepoRoot <path-to-repo> `
    -Exclude '*/tests/*','*/policies/*' -IgnoreName 'Serilog' -Term 'lab.example.internal' -FailOnError
```

- **Errors are blocking**: a private repository name, the author's name or a `-Term` value.
- **Review items need judgement**: a public repository or the owner login named outside example
  wording ("for example", "such as"), a real-world-example section or file, an `examples/` or
  `templates/` folder, or a later mention of a name the file already introduced as an example.
  Reframe a legitimate reference as an example library; remove anything else.
- Forks and one-word names such as `rust` collide with technology names, so forks are skipped and
  one-word names match only as `owner/name`. Pass genuine collisions with `-IgnoreName`.
- The output names private repositories; keep it local.
