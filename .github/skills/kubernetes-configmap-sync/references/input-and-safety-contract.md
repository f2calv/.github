# Inputs and Implementation Safety Contract

Read before constructing an invocation or evaluating the tool's payload, path and write guarantees.

## Inputs And Prerequisites

PowerShell 7.4+, Git and Mike Farah `yq` v4 must be installed locally. No tool installation,
network access, cloud operation, commit or push is performed by the script.

`SourceRoot` is an explicit absolute directory, independent of the script installation path.
`SourcePath` must be inside it. `TargetRoot` must be an explicit absolute Git worktree root and
`TargetPath` must be inside it. All path ancestors, including ancestors above these roots, must be
ordinary directories rather than symbolic links or reparse points. The existing target must be
tracked, clean against HEAD and the index, and not assume-unchanged or skip-worktree.

| Input | Meaning |
| --- | --- |
| `SourceRoot` | Explicit absolute root containing the source and optional local data |
| `SourcePath` | Source-root-relative or absolute contained UTF-8 file |
| `TargetRoot` | Absolute GitOps checkout root |
| `TargetPath` | Checkout-relative or absolute contained existing manifest |
| `ConfigMapName` | Exact existing `metadata.name` |
| `ConfigMapNamespace` | Exact existing explicit `metadata.namespace`; no default inference |
| `DataKey` | Exact existing string key under `data` |
| `Format` | Explicit `Json`, `Xml` or `Text`; never inferred from a filename |
| `XmlRoot` | Optional required XML local root name; domain wrappers can require it |
| `LocalConfigPath` | Optional source-root-relative gitignored `.psd1` with the inputs below |
| `ReviewedNonSecret` | Required acknowledgement of the complete source review |
| `WhatIf` | Validate and construct/verify the candidate entirely in memory; do not write |

Use [the local-data template](../assets/sync.local.psd1.example). Copy it to `sync.local.psd1`
inside the caller's source root and add that populated name to the caller's `.gitignore` **before**
filling it in. Import uses `Import-PowerShellDataFile`, not execution. Unknown keys and non-string
values are rejected; explicit parameters take precedence. `SourceRoot`, approval and common
PowerShell parameters cannot come from local data. Existing caller-specific deployment data must
be mapped explicitly, not imported under incompatible key names.

## Implementation Boundaries

- Source bytes are strict UTF-8 (an optional UTF-8 BOM is treated as an encoding marker), at most
  1 MiB. JSON/JSONC allows comments and trailing commas. XML uses `XmlReader` with DTDs prohibited,
  a null resolver and a character bound. XML encoding declarations must agree with UTF-8.
- The aggregate decoded `data` and `binaryData` payload must fit 1 MiB. The input manifest has an
  additional 8 MiB processing bound. These checks do not replace API-server schema/admission checks.
- All `yq` input/output is in memory via UTF-8 `ProcessStartInfo` stdin and captured pipes.
  Arguments contain fixed expressions only; no source text, values or filenames are passed to
  `yq`. No process-wide encoding or environment changes are required.
- The candidate is generated from the parsed manifest. All surrounding **semantic** metadata,
  other keys and values must match exactly. YAML comments, presentation, quoting and anchors may
  be reformatted; do not use this tool if lexical preservation of the manifest is required.
  Multiple documents and duplicate YAML mapping keys are rejected.
- Extracted text must equal the normalized source ordinally, including its ending, and pass source
  validation again. No-change compares normalized text and leaves original target bytes untouched.
- Recheck paths, original bytes and Git state immediately before writing. Verify the written bytes
  and parsed result; restore original bytes on write/verification failure. The tool needs exclusive
  local access while running: it is not an atomic multi-process transaction or a crash-recovery
  mechanism. Do not use untrusted concurrently modified directories or concurrent editors.
- The script acknowledges a human review; it is not a secret/PII detector or repository visibility
  verifier. Errors suppress parser/tool payloads. Do not enable PowerShell tracing or debugging
  that dumps local variables.
