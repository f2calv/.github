# Metadata and Repository Configuration

Read when authoring sidecars, APM manifests or repository-specific framework settings.

## Sidecar

Every skill folder has `skill.metadata.yaml`, validated by the
[schema](../skill-metadata.schema.json). The component ID is the folder name.

```yaml
# yaml-language-server: $schema=../skill-library/skill-metadata.schema.json
version: 1.0.0
facets: [documentation, architecture]
required:
  - id: repository-privacy
    version: 1.0.0
related:
  - id: github-issues-and-pull-requests
    reason: Publish or track an ADR as a GitHub issue.
externalFiles:
  - .github/instructions/markdown.instructions.md
```

- `facets` are search tags: catalog `tags`, `/speckit-skill-library search` terms and plugin
  `keywords`. Reuse an existing facet before inventing one.
- `required` skills are always installed with this one, at the pinned version.
- `related` skills are offered with their `reason`; the user chooses whether to install them.
- `externalFiles` are repository-root-relative files under `.github/`, outside the folder, that the
  skill links to, typically instructions. Everything committed in the folder is packaged
  automatically; link other repository files by URL.
- Do not hand-edit `version` or required pins; use `Set-SkillVersion.ps1`.

The [sidecar reference](https://github.com/f2calv/.github/blob/main/docs/skill-metadata.md) explains
every field for human readers.

An optional `apm.yml` beside the sidecar makes a skill installable with APM (ADR 0003; `docs-adr` is
the pilot). `Test-SkillLibrary.ps1` requires its `name` and `version` to match the sidecar and its
`dependencies.apm` to list exactly `<owner>/<repo>/.github/skills/<id>#<id>/<version>` for each
required skill and `<owner>/<repo>/<file>#<this-id>/<this-version>` for each external file; edit it
after every bump. The Spec Kit and Agent Plugin packages leave it out.

## Repository Configuration

`.github/skill-library.config.yaml`, validated by the
[configuration schema](../skill-library-config.schema.json), holds every value that differs between
repositories using this framework, so the scripts and the bootstrap stay identical everywhere
(ADR 0004):

```yaml
# yaml-language-server: $schema=skills/skill-library/skill-library-config.schema.json
catalogUrl: https://<owner>.github.io/<repo>/catalog.json   # packaged into the bootstrap as skill-library.json
pluginNamespace: io.github.<owner>.skill-library             # plugin.json extensions key
catalogueDocument: docs/skills.md                            # optional; omit to skip the catalogue check
```

Every script fails without it, and rejects `example.com` or `com.example` template values. The
bootstrap helpers take the catalog from `-CatalogUrl`, then `SKILL_LIBRARY_CATALOG_URL`, then the
packaged `skill-library.json`; only commands that read the catalog fail when none is set.
