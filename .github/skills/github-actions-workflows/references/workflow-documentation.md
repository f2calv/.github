# Documenting Complex Workflows

Read when branching, artifacts, platform fan-in or credential boundaries need more than a catalog row.

## Document Complex Workflows

Use the [architecture diagrams skill](../../docs-architecture-diagrams/SKILL.md) when branching,
matrix fan-out/fan-in, artifact transfer or credential boundaries make the catalog insufficient.
Keep simple pass-through workflows in the catalog rather than creating an architecture page for each.

1. Trace actual `needs`, conditions, scripts and nested actions before drawing. Distinguish
   caller-owned dependencies from callee orchestration, and execution order from action references.
2. Explain the hand-off artifact and its consumer, including identity and coverage checks. For
   multi-platform images, show an index referencing per-platform manifests, not merged binaries;
   separate registry digest publication from archive-based no-publication verification.
   Keep platform inputs distinct from index evidence so retries cannot ingest their own outputs.
3. Include a minimal caller with its permission union, runner selection, required secrets and
   explicit side-effect gates. Trace each off switch: disabling release or publication may still
   allow edits, authentication, tests or another publishing step.
4. Link the catalog to the topic page and state which behavior is source-derived, locally checked
   or still awaiting hosted CI, authentication or deployment validation. Mark unreleased contracts
   rather than implying an existing floating alias already supports them.
