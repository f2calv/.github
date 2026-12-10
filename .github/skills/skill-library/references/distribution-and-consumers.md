# Distribution and Consumer Installation

Read when building, releasing, publishing Pages or managing a consumer installation.

## Build and Release

```powershell
./.github/skills/skill-library/scripts/Build-SkillExtension.ps1 -Id docs-adr -OutputDirectory ./artifacts
./.github/skills/skill-library/scripts/Publish-SkillRelease.ps1 -DryRun
```

A build packages committed files only and refuses uncommitted changes. The ZIP contains
`extension.yml` and the files under `resources/<repository path>`, so relative links between the
skill and its external files still resolve. Rebuilds are byte-identical.

### Agent Plugins

Every skill release also carries `<id>-<version>-plugin.zip`, an
[Agent Plugins](https://agent-plugins.org/specification) v1.0.0 package; add `-AgentPlugin` to a
local build to produce it. ADR 0002 under `docs/` records the design.

- `plugin.json` maps id, version, description and facets; `required` and `related` go under the
  configured `pluginNamespace` extension key because the format has no dependencies.
- The skill sits at `skills/<id>/`; external files drop their `.github/` prefix, so
  `../../instructions/<file>` links still resolve inside the plugin. `Test-SkillLibrary.ps1` rejects
  external files outside `.github/` before they can fail the build.
- `SKILL.md` frontmatter fields outside the [Agent Skills](https://agentskills.io/specification)
  set, such as `argument-hint` and `user-invocable`, move into `metadata` as strings in the package
  only. Sources keep them for VS Code.
- `Test-SkillLibrary.ps1` checks the normalised frontmatter: `name` matches the folder, a
  1-1024 character `description`, `compatibility` up to 500 characters and string `metadata`.
- Instructions in a plugin are linked reference files; clients do not apply them by `applyTo`.
- Releases published before this packaging have no plugin asset; a skill gains one on its next bump.

On `main`, CI runs `Publish-SkillRelease.ps1`. Every component whose version has no tag is published
as GitHub Release `<id>/X.Y.Z`, which also creates that tag on the merge commit. Then `catalog.json`
and an `index.html` listing every skill are regenerated from all releases and deployed to GitHub
Pages, which serves the configured `catalogUrl`. The ZIPs stay on the releases. Published releases are
never changed. Versions live only in sidecars and tags; `package.json` holds test scripts.

For a read-only preview, use `Publish-SkillRelease.ps1 -CatalogOnly`: it builds the catalog from
existing immutable releases without publishing pending versions. `-RefreshCatalog` refreshes the
catalog after the normal release pass even when no version was published. Shared Pages consumers
assemble their outputs with that authoritative catalog before the single site deployment.

Pages needs a one-time repository setting with the GitHub Actions source; the repository baseline
does not manage it because few repositories publish a site:

```powershell
gh api -X POST repos/<owner>/<repo>/pages -f build_type=workflow
```

The `skill` bootstrap extension lives in [src/skill-library-extension](../../../../src/skill-library-extension).
It is versioned in its `extension.yml` and released as `skill/X.Y.Z` the same way.

For a local end-to-end test, add `-CatalogBaseUrl http://localhost:8765/` to a build, serve the output
directory on that port, and set `SPECKIT_CATALOG_URL` and `SKILL_LIBRARY_CATALOG_URL` to its
`catalog.json` in the consumer.

## Install in a Consumer

```powershell
specify init --here --integration copilot --script ps
$env:SPECKIT_CATALOG_URL = '<catalogUrl from .github/skill-library.config.yaml>'
specify extension add skill
Remove-Item Env:SPECKIT_CATALOG_URL
```

`--script sh` and `--script py` select the Bash and Python variants of the helper instead; the
command's `scripts` map names all three, and their behaviour is identical.

These variants remove the installer's PowerShell dependency only. Before executing an installed
skill's `.ps1` script, follow the [runtime preflight](powershell-runtime.md) in the environment where
it will run.

Then use `/speckit-skill-library search architecture`, `/speckit-skill-library install docs-adr` and
`/speckit-skill-library load docs-adr`. The command plans the install, asks which related skills to
add and runs `specify extension add` for each skill in dependency order. Spec Kit verifies each
archive's SHA-256 from the catalog and unpacks skills under `.specify/extensions/<id>/`, which
Copilot never scans, because Spec Kit 1.2.3 has no skill package type. The helper therefore copies
each enabled skill's `resources/.github/` into the workspace `.github/` after every install,
upgrade, `remove`, `prune` and `sync`, recording each copy's SHA-256, skill, version and date. It
replaces or deletes a copy only while its bytes match that record and reports modified or unmanaged
files as `Kept`.
`/speckit-skill-library upgrade-all` moves every installed skill to its latest catalog version with
`specify extension add --force`, required skills first, and installs skills an upgraded version
newly requires. It offers related skills that an upgraded version newly lists and reports skills no
chosen skill requires any more; `/speckit-skill-library prune` removes those with
`specify extension remove --force`, and `remove <id>` removes one chosen skill nothing else requires.
The helper records whether each skill was chosen or only
required, with its version and enabled flag, in `.specify/extensions/.skill-library.json`, because
Spec Kit's registry stores only versions; skills installed before that file existed count as chosen
and are never pruned. Spec Kit has no install or uninstall hooks and cannot protect an extension, so
every command except `help` warns about skills removed, installed, upgraded, enabled or disabled with
`specify extension` directly, and each skill's generated `extension.yml` description says it is
managed by the skill library.
`upgrade-all` does not upgrade the `skill` bootstrap, which `specify extension add skill --force`
replaces.

Every script in `scripts/` has a matching `tests/<Name>.Tests.ps1`; the consumer helper's tests live
there too so they are not packaged into the bootstrap. A repository test enforces the pairing.
