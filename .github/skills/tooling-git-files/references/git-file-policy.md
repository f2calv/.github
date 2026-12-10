# Git File Policy

Apply through the [Git repository files workflow](../SKILL.md). This is the canonical tracked-file
policy; local and global ignore mechanics remain with
[local overrides](../../tooling-local-overrides/references/ignore-and-overlay-procedures.md).

## Ignore Baseline and Custom Rules

Use GitHub's [VisualStudio.gitignore](https://github.com/github/gitignore/blob/main/VisualStudio.gitignore)
as the default baseline. Resolve the latest commit affecting that file on the upstream default
branch, then retrieve the file at that immutable commit. Record the full commit in the custom
section. If retrieval fails, report the failure; do not silently substitute a cached, handwritten
or supposedly current template.

Keep the upstream template intact, including comments and ordering, apart from normalizing its
text to LF and ensuring a final newline. Do not edit upstream rules in place, intermingle local
rules, or trim unused-looking sections. Follow it with exactly one final section:

```gitignore
#Custom
# Upstream: github/gitignore VisualStudio.gitignore @ <full-commit-sha>

# Local configuration
appsettings.Local*.json
appsettings.*.Local.json

# Generated output
/.preview-output/

# Exceptions to upstream rules
!/src/Example/fixtures/sample.log
```

Include only groups and rules that the repository actually needs; the example is not a mandatory
set of exclusions. Keep the provenance comment even when there are no custom patterns.

For .NET repositories using local configuration, verify both filename families above, including
test-local overlays, at root and project depth. Base, deployment and automated-test configuration
without a local marker must remain eligible for tracking; do not use `appsettings*.json`.

- Consolidate previous custom sections, scattered additions and exceptions into this section.
  Preserve meaningful comments and order-sensitive overrides; group by purpose, not by author.
- Remove a custom rule only when upstream or another retained rule demonstrably supplies the same
  behavior. Similar text is not proof: anchoring, directory scope and case can change its meaning.
- Compare against the recorded historical upstream revision when available. Without provenance,
  inspect the entire old file against the new baseline; do not guess that every differing line is
  obsolete. Restore intentional changes to upstream behavior as explicit custom overrides.
- When a new upstream exclusion catches required source, fixtures, lockfiles, shared editor
  configuration or deployment inputs, add a narrow, verified exception in the custom section.
  If a parent directory is excluded, follow the linked ignore-semantics procedure to make it
  traversable before re-including a child.
- Preserve justified nested ignore files and evaluate their precedence. Do not flatten them or
  copy the full baseline into each project directory.
- Use unanchored root rules when the same filename family must be ignored in every project
  directory; use root-anchored paths for repository-root-only output.
- For an additional ecosystem, add only required rules, grouped with attribution to that
  ecosystem's upstream template. Use a different primary baseline only for an explicitly recorded
  repository deviation; do not silently choose another template based on the language.

## Attributes

`.gitattributes` governs Git normalization and checkout behavior; `.editorconfig` governs editor
formatting. Align them without claiming that either substitutes for the other. The default is LF
for text, with CRLF for Windows command scripts:

```gitattributes
* text=auto eol=lf
*.[cC][mM][dD] text eol=crlf
*.[bB][aA][tT] text eol=crlf
```

Use Git attributes patterns, not shell brace expansion: `*.{cmd,bat}` does not match those two
extensions in Git. Place specific overrides after defaults and inspect nested attributes and
`info/attributes` when the effective result differs.

- Keep binary files outside text normalization. Add an explicit `binary` or `-text` override only
  when auto-detection is insufficient or a file format requires it; never apply `text` globally.
- Preserve LFS filter, diff, merge and `-text` attributes. Do not enable LFS, migrate history, or
  replace stored files with pointers without separate approval and a working consumer toolchain.
- Add `diff`, `merge`, `working-tree-encoding`, `export-ignore`, `export-subst` or hosting-specific
  attributes only for a demonstrated need. Custom drivers require configuration outside this file.
  Archive exclusions must not remove files consumers need to build, install or comply with licenses.
- Changing attributes can expose existing normalization differences. Inspect first; obtain
  separate approval before `git add --renormalize` or a broad line-ending rewrite, and keep it
  separate from unrelated changes. Do not change `core.autocrlf` or global configuration to hide drift.

## Optional Git Files

Do not create all possible Git files as boilerplate.

| File or mechanism | Use only when |
| --- | --- |
| `.gitmodules` | Real submodules exist; preserve path, URL and revision intent. Do not introduce submodules as housekeeping. Use [Dependabot](../../github-dependabot/SKILL.md) for automated revision updates. |
| `.mailmap` | An approved author-identity mapping is necessary; names and email addresses require explicit privacy review before publication. |
| `.git-blame-ignore-revs` | Existing formatting-only commits warrant exclusion; use full commit IDs and verify their contents. Configure `blame.ignoreRevsFile` only with consent; the file alone does not activate it. |
| `.gitkeep` | A genuinely required empty directory needs a tracked placeholder. Git gives this name no special meaning; prefer a useful README or create runtime directories in code when appropriate. |
| `.gitconfig`, hooks or `.git/` metadata | A specific local setup requires them. A tracked `.gitconfig` does not activate itself; never commit `.git/` internals or install hooks as a side effect. |

GitHub governance files are not Git configuration. Route repository settings, ownership,
contribution policy and automation to their existing central owners rather than expanding this
skill into a second GitHub baseline.

## Migration and Verification

1. Capture the original status and staged state through the local-overrides inspection procedure.
   Inventory tracked Git files, nested rules and existing attributes; do not expose private
   ignored filenames or configuration values in public reports.
2. Resolve and retain one immutable upstream snapshot for the approved batch. For each repository,
   classify old rules as upstream, necessary custom behavior, equivalent redundancy or unresolved.
   Stop that repository on unresolved intent rather than deleting protection.
3. Preview the reconciled files and identify newly ignored or newly exposed paths. Preserve existing
   secret and local-configuration exclusions before writing; never automatically untrack files.
   For a fleet, validate a representative pilot covering relevant stacks and exceptions first.
4. Verify the baseline portion equals the retrieved upstream text after LF normalization, followed
   by exactly one `#Custom` section. Confirm custom additions and negations occur only there.
5. Probe representative generated paths and safe synthetic local-configuration paths at root and
   project depth using `git check-ignore -v --no-index`. Require the tracked ignore files, not
   personal/global rules, to supply intended matches. Verify required source, lockfiles, fixtures,
   shared configuration and custom exceptions remain eligible for tracking. Read the winning rule
   and negation marker; command success alone does not prove a path is excluded.
6. Separately run `git ls-files -ci --exclude-standard` and compare against the original result to
   detect tracked files caught by new rules. Investigate every new match; existing matches are
   evidence to review, not permission to remove files. Verify any tracked local/private files
   without copying their values into reports.
7. Check effective attributes with `git check-attr text eol diff merge filter -- <paths>` and
   normalization with `git ls-files --eol -- <paths>`. Include shell scripts, mixed-case Windows
   command extensions and actual binary/LFS files when present. Verify expected values, not just
   command exit codes. Do not stage files to make checks pass.
8. Run approved repository lint and focused checks. Inspect only relevant changes and formatter
   fallout, confirm the original staged state is unchanged, and report unrun checks explicitly.
   Report the per-repository outcome and upstream revision before expanding the batch.

## References

- [Git attributes](https://git-scm.com/docs/gitattributes)
- [Attribute inspection](https://git-scm.com/docs/git-check-attr)
- [Tracked and ignored file inspection](https://git-scm.com/docs/git-ls-files)
- [GitHub ignore templates](https://github.com/github/gitignore)
