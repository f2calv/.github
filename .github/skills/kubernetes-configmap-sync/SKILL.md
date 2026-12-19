---
name: kubernetes-configmap-sync
description: 'Embed a complete reviewed non-secret UTF-8 file in one existing tracked ConfigMap data key. Use for JSON or JSONC appsettings, XML including KNX exports, plain text, configuration drift checks and local GitOps preparation. Not secret synchronization, deployment or live cluster mutation.'
argument-hint: '[source file] [check|sync]'
---

# Sync File To ConfigMap

Before running bundled PowerShell scripts, follow the [runtime preflight](../skill-library/references/powershell-runtime.md).

Use the [script](./scripts/Set-ConfigMapFromFile.ps1) to replace **one existing `data` string**
in **one existing, single-document ConfigMap**. The source is authoritative: embed the complete
text, normalizing CRLF and CR to LF only. Preserve whitespace, comments within the source, ordering,
and trailing newlines. Do not parse and reserialize JSON or XML as the embedded value.

## Privacy And Approval

- ConfigMaps are not secret stores. Obtain explicit review that the entire source contains no
  secrets before passing `-ReviewedNonSecret`. If it contains credentials, stop and move them to
  the application's secret provider; never filter or silently redact a partial ConfigMap copy.
- User content or personal data requires explicit approval for the intended **private** GitOps
  destination. Establish repository visibility separately; neither file names nor
  `-ReviewedNonSecret` establish privacy or authorize publication.
- Never print, diff, summarize or send payloads through model tools. No payload in logs, process
  arguments, environment variables, scratch files, transcripts or test reports. Review sensitive
  source locally outside the model-visible transcript.
- Obtain approval for the particular target before a real write. Synchronization, commit, push,
  validation tests and deployment are separate permissions.

## Inputs And Prerequisites

Require local PowerShell 7.6+, Git and Mike Farah `yq` v4. Read the [input and local-data contract](references/input-and-safety-contract.md#inputs-and-prerequisites): explicit contained source/target roots, exact tracked clean ConfigMap identity/key, format and review approval are mandatory. Never infer namespace, privacy or format from filenames.

## Workflow

1. Confirm the privacy review, approved source root, target repository visibility, exact name,
   namespace and existing key. Stop on ambiguity, a secret, or an immutable ConfigMap.
2. Invoke this skill's script by its discovered absolute path (never assume a sibling checkout).
   A synthetic invocation from a caller repository is:

   ```powershell
   & $SyncScript -SourceRoot 'C:\work\example-source' `
       -LocalConfigPath 'sync.local.psd1' -ReviewedNonSecret -WhatIf
   ```

3. `-WhatIf` checks source syntax, path containment, tracking/cleanliness, tool identity, target
   identity, size and candidate equivalence. It returns `Unchanged` if already equal, or reports
   the proposed replacement without writing. It is not a drift-failure exit code.
4. Obtain target-specific approval, then repeat without `-WhatIf`. Results are `Updated` or
   `Unchanged`; the command returns nonzero on failure. Only the target file may change.
5. Show `git diff --stat`, not the full diff. Capture `git diff --check` privately and report only
   its status: Git's diagnostic output can quote embedded content. Run approved repository
   manifest/lint checks with equivalent output discipline; obtain approval before tests.
6. Obtain separate commit/push approval. Let GitOps reconcile through its normal process; never
   apply, patch or edit the live ConfigMap. A local file update is not deployment validation.

## Implementation Boundaries

Read the [implementation boundaries](references/input-and-safety-contract.md#implementation-boundaries) before use: strict UTF-8 and size limits, no payload in subprocess arguments, semantic rather than lexical YAML preservation, ordinal source equivalence and exclusive local access. This tool is not a secret detector, an atomic multi-process transaction or deployment validation.

## Validation And Consumer Migration

The complete local workflow and focused synthetic regression suite are provided; no live source,
private deployment coordinates, GitOps write or reconciliation is validated by creating this skill.

After explicit approval, run:

```powershell
& "$SkillRoot\scripts\Invoke-Tests.ps1"
```

The runner pins Pester 5.7.1 and uses a project-local disposable test area, not system temporary
storage. Fixtures are synthetic; Git and `yq` are exercised locally, with mocks for failure paths.
Do not install missing dependencies silently.

Repository-specific wrappers retain domain requirements and caller configuration. Keep existing
scripts/callers until their parameter mappings, namespace, privacy approval and behavior have been
validated; leave a colocated migration TODO in those wrappers. Do not claim this skill has migrated
existing automation simply because it is discoverable.

## Maintaining This Skill

- Recheck `yq` v4 stdin, duplicate-key detection and YAML/JSON round-tripping when `yq` changes.
- Recheck PowerShell/.NET UTF-8, XML and `ProcessStartInfo` behavior after runtime upgrades.
- Recheck Git clean/tracking flags and Kubernetes ConfigMap limits when those tools change.
- Keep these drift triggers as Markdown bullets: the central skill metadata regression requires
  at least one list item in this section.

Extend synthetic cases for every changed safety boundary before migrating another caller.

Retain explicit byte-array read overloads and ordinal BOM comparisons: PowerShell span conversion
can read into a copy, and culture-sensitive comparisons can treat a BOM as ignorable. Git's
`check-ignore` accepts file paths but rejects literal-pathspec magic; keep that invocation distinct
from commands that accept pathspecs.
