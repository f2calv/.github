# Helm Troubleshooting

Load for dependency, schema, rendering, packaging, dashboard or shared-workflow failures.

## Troubleshooting

* If a dependency alias renders nothing, verify the alias key, `condition`, and parent values path.
* If schema validation rejects dependency values, check whether the umbrella schema incorrectly
  closes or duplicates the dependency contract.
* If `--no-dependencies` makes a schema generator skip a local chart whose name also appears as a
  dependency, split generation into one chart-scoped hook per local chart.
* Keep expected-failure fixtures outside a chart-testing `ci/` directory when every file there is
  treated as a success case. Execute those fixtures from a dedicated test script.
* If packaged fixtures or source files appear in the archive, review `.helmignore` and inspect the
  generated package.
* In Helm templates, `default true $value` converts an explicit `false` back to `true`; use
  `hasKey` when a boolean defaults on but must remain explicitly disableable.
* Aggressive `{{- ... -}}` trimming around ranged multi-document templates can join a document
  separator to the previous YAML line. Render multiple entries and parse the result, not just one.
* If Grafana tokens fail Helm parsing, remove whole-document `tpl` and use exact placeholder
  replacement.
* If a dashboard appears twice, find every release emitting the same UID and assign one owner per
  environment.
* If Argo CD renders different resources than the CLI example, compare chart version, dependency
  lock, values precedence, namespace, and capabilities.
* If the shared `helm-chart-package` workflow fails with "helm version is managed by the
  devcontainer.json", the repository has no `.devcontainer/devcontainer.json`. The workflow reads
  the Helm version from its `kubectl-helm-minikube` feature, so add a dev container that pins `helm`
  (never `none`) and cover it with the `devcontainers` Dependabot ecosystem.
