---
name: skill-library
description: 'Version, package, release and install skills as Spec Kit extensions and Agent Plugins, and author or audit instructions and skills against a context budget: sidecars, version bumps with pin cascade, deterministic builds, portable frontmatter, the GitHub Pages catalog and token measurement. Use when changing a sidecar or skill version, fixing a failed version check, building or installing packages, or writing, splitting or auditing instructions and skills for token efficiency.'
---

# Skill Library

Each skill in `.github/skills/` is an independently versioned component, released as a Spec Kit
extension. The [ADR](https://github.com/f2calv/.github/blob/main/docs/adr-0001-skill-library-distribution.md)
records the design and delivery status.
Native consumption of the folders is unchanged. Tooling needs PowerShell 7.6+, Git and Mike Farah
`yq` v4 on Linux, macOS or Windows; install `yq` with `winget install MikeFarah.yq`, `brew install yq`
or your Linux package manager.

Before running scripts, use the [runtime preflight and installation choices](references/powershell-runtime.md).
The Bash/Python consumer helpers do not require PowerShell, but installed skills' scripts may.

## Sidecar

Every skill has an independently versioned `skill.metadata.yaml`. Keep required pins exact, declare linked skills and external files, and never hand-edit versions. Follow the [sidecar and APM contract](references/metadata-and-configuration.md#sidecar) when changing metadata.

## Repository Configuration

Keep repository-specific framework values in `.github/skill-library.config.yaml`, not scripts. The [configuration contract](references/metadata-and-configuration.md#repository-configuration) defines its schema and bootstrap precedence.

## Author and Audit

Write, split and audit instructions and skills against the context budget in the
[authoring reference](references/authoring-and-context-budget.md): what every surface costs, what
belongs always-on, how to scope `applyTo`, description and front-matter style, and how to move
detail into references without losing rules. Measure before and after a change:

```powershell
./.github/skills/skill-library/scripts/Measure-CustomizationContext.ps1 -Root ./.github
```

It reports always-on and per-file instruction tokens, description tokens and the largest skills,
and warns on each budget breach; `-FailOnBudget` makes a breach fail.

## Validate and Bump

After adding or changing any skill, before committing:

```powershell
git fetch --tags
./.github/skills/skill-library/scripts/New-SkillMetadata.ps1                    # scaffold sidecars for new skills
./.github/skills/skill-library/scripts/Set-SkillVersion.ps1                     # patch every changed released skill
./.github/skills/skill-library/scripts/Set-SkillVersion.ps1 -Id dotnet-redis -Bump minor
./.github/skills/skill-library/scripts/Test-SkillLibrary.ps1
```

Fetch tags first: the checks compare against `<id>/X.Y.Z` tags that CI creates on GitHub. Without
them every skill looks unreleased and the local check passes while CI fails.

Scaffolding, validation and packaging exclude Git-ignored local skill folders and the `speckit-*`
skills that `specify init` generates. If one appears in a
missing-sidecar error, repair ignore discovery rather than adding it to the public catalog.

`New-SkillMetadata.ps1` seeds `version: 1.0.0`, a facet from the folder prefix, related skills from
links to other skill folders and external files from links to other repository files. Review it:
replace generic `Linked from ...` reasons and move genuinely mandatory skills to `required`.

`Test-SkillLibrary.ps1` runs in CI. It fails when a skill has no sidecar, sidecars are invalid,
a document in a skill links to another skill not listed as required or related, or to a repository
file not listed in `externalFiles`, `docs/skills.md` does not list every skill once at its current
version,
required skills form a cycle, a skill or its external files changed since its last `<id>/X.Y.Z` tag
without a version bump, a version is more than one patch, minor or major step past its last tag,
or a required pin differs from the required skill's version. Each error names the script that fixes it.

A skill gets at most one bump per branch, however many times it changes before the pull request
merges: `1.0.0` becomes `1.0.1`, not `1.0.3`. `Set-SkillVersion.ps1` bumps from the last released
tag, so rerunning it during a long session is safe and never stacks bumps. It updates the pins
in skills that require the bumped skill and gives released dependents a patch bump, recursively.
Unreleased skills are never bumped: their first release uses the authored version. Use `major` for
breaking guidance changes, `minor` for new capability and `patch` for fixes.

## Build and Release

Build only committed, validated source; releases and their assets are immutable. Read [packaging, Agent Plugins and release orchestration](references/distribution-and-consumers.md#build-and-release) before building or publishing. A build does not authorize publication.

## Install in a Consumer

Use the managed bootstrap rather than copying skills by hand. Read [installation, upgrade, removal and drift ownership](references/distribution-and-consumers.md#install-in-a-consumer) before changing a consumer. Keep bootstrap upgrades separate from `upgrade-all`.

## Maintaining This Skill

- Runtime installation sources, supported stable/LTS releases, WSL-native execution and packaged
  copies of the shared runtime guide whenever prerequisites or distribution behavior changes.
- New framework files (scripts, schemas, bootstrap files, test setup) go into the upstream
  [vendoring manifest](https://github.com/f2calv/.github/blob/main/.github/skills/skill-library-vendoring/framework.yaml)
  in the same change, and must read repository-specific values from
  `.github/skill-library.config.yaml`, never hardcode them.
- Context budgets and the cost model whenever a client changes how it loads instructions, skill
  descriptions or skill resources; lessons from each library audit go in the authoring reference.
- Spec Kit releases: recheck `extension.yml` fields, `provides.templates`, the catalog `releases`
  format, `SPECKIT_CATALOG_URL` precedence and the catalog cache file naming used by the helper.
  Watch for extension install or remove lifecycle hooks or a protected/managed-by field, which
  would let the helper's drift warnings become a prompt at removal time.
- `yq` major versions: recheck `-i` comment preservation and YAML/JSON conversion.
- Git ignore discovery on Windows and paths requiring Git quoting: verify ignored skills with and
  without sidecars remain excluded, and Git failures are reported rather than treated as unignored.
- GitHub release asset URLs for tags containing `/`, and the Pages URL for a dot-named repository.
- `actions/upload-pages-artifact` and `actions/deploy-pages` major versions and permissions.
- `specify extension add --force` semantics, which `upgrade-all` relies on.
- Agent Plugins and Agent Skills specification versions: the `$schema` URL, the closed manifest
  fields, the portable frontmatter field list and name, description and compatibility limits.
