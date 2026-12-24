# Skill Catalogue

Each skill is a self-contained workflow under [.github/skills](../.github/skills/). Copilot loads a
skill when a request matches its description, or when invoked directly, such as `/docs-readme`.
Follow the linked `SKILL.md` for prerequisites, safety gates and detailed commands. The Version
column shows each skill's current version; `Set-SkillVersion.ps1` updates it and the pull request
gate rejects a stale or missing row.

## Documentation and Repository Hygiene

| Skill | Version | Use it for |
| --- | --- | --- |
| [README authoring](../.github/skills/docs-readme/SKILL.md) | `1.0.2` | Consumer-focused documentation for public and private applications, libraries, Actions, workflows and infrastructure |
| [MkDocs and Pages](../.github/skills/docs-mkdocs/SKILL.md) | `1.0.1` | Public documentation sites, pull-request validation and coordinated Pages publication that preserves catalogs and chart feeds |
| [ADR authoring](../.github/skills/docs-adr/SKILL.md) | `1.0.7` | Evidence-backed architecture decisions kept current across sessions, with optional GitHub issues labelled adr |
| [Architecture diagrams](../.github/skills/docs-architecture-diagrams/SKILL.md) | `1.1.1` | Top-down Mermaid views from system context to components, runtime scenarios, flows and dependency graphs, with README versus `docs/` placement |
| [Document conversion](../.github/skills/document-conversion/SKILL.md) | `2.0.0` | Local Markdown-to-PDF rendering, embedded-text extraction to Markdown drafts and PDF page previews |
| [Repository baseline](../.github/skills/github-repository-baseline/SKILL.md) | `2.0.0` | Auditing and reconciling GitHub settings, default-branch rules and analysis requirements |
| [Repository privacy](../.github/skills/repository-privacy/SKILL.md) | `2.0.0` | Checking public changes for personal data, credentials and private-system details; stripping agent attribution before a push |
| [Issues](../.github/skills/github-issues/SKILL.md) | `1.0.0` | Issue forms, triage, backlog audits, migration and delivery readiness |
| [Pull requests](../.github/skills/github-pull-requests/SKILL.md) | `1.0.0` | Branch-wide descriptions, Dependabot folding, review findings and merge gates |
| [Archive repository](../.github/skills/github-repository-archive/SKILL.md) | `1.0.2` | Explicitly requested retirement, archiving and optional local cleanup |
| [Summarize for PR](../.github/skills/repository-pr-summary/SKILL.md) | `1.0.1` | An explicitly requested temporary branch-change summary for review |
| [Dependabot management](../.github/skills/github-dependabot/SKILL.md) | `1.0.2` | Coverage, grouping and troubleshooting across dependency ecosystems |
| [GitHub runners](../.github/skills/github-runners/SKILL.md) | `1.0.0` | Single-job self-hosted runners on Kubernetes or Docker on Windows 11: add, check, update and remove |
| [GitHub Actions workflows](../.github/skills/github-actions-workflows/SKILL.md) | `1.2.0` | Composing CI from shared reusable workflows, starter templates and releasing shared-workflow changes safely |

## Tooling and Agent Setup

| Skill | Version | Use it for |
| --- | --- | --- |
| [Pre-commit management](../.github/skills/tooling-pre-commit/SKILL.md) | `2.0.0` | Configured lint hooks, pinned runtimes and native, Docker or Podman execution |
| [EditorConfig management](../.github/skills/tooling-editorconfig/SKILL.md) | `2.0.0` | Shared formatting profiles, analyzer rules and drift |
| [Git repository files](../.github/skills/tooling-git-files/SKILL.md) | `1.0.0` | Upstream VisualStudio ignore templates, custom sections, attributes, optional Git metadata and safe fleet alignment |
| [Local overrides](../.github/skills/tooling-local-overrides/SKILL.md) | `1.0.5` | Ignore precedence and local-only Copilot instructions, skills and tool configuration |
| [REST Client requests](../.github/skills/tooling-rest-client/SKILL.md) | `1.0.2` | Structured HTTP requests, authentication examples and secret handling |
| [Vite tooling](../.github/skills/tooling-vite/SKILL.md) | `1.0.0` | Scaffolding, compatible toolchains, TypeScript checks, asset resolution and production hosting paths |
| [Script tests](../.github/skills/scripting-tests/SKILL.md) | `1.1.1` | Pester, pytest and bats-core suites for PowerShell, Python and Bash scripts, fakes on PATH and cross-language parity |
| [Dev Containers](../.github/skills/containers-devcontainer/SKILL.md) | `2.0.0` | Development images, Features, lifecycle commands and editor integration |
| [Spec Kit bootstrap](../.github/skills/spec-kit-bootstrap/SKILL.md) | `2.0.0` | Spec-driven development setup for new or existing repositories, with a Specify-ready Dev Container |
| [Spec Kit session tutor](../.github/skills/spec-kit-guide/SKILL.md) | `1.1.0` | Where you are in a feature, the last observed command, recommended next actions and optional-stage shortcuts |
| [Skill library](../.github/skills/skill-library/SKILL.md) | `2.0.0` | Skill sidecars, version bumps, Spec Kit extension releases, `/speckit-skill-library` installation and context-budget authoring |
| [Skill library vendoring](../.github/skills/skill-library-vendoring/SKILL.md) | `2.0.0` | Adopting and upgrading the skill-library framework in another repository from release tags, with a lock and a clean hard cut |

## Browser Frontends

| Skill | Version | Use it for |
| --- | --- | --- |
| [D3 rendering and interaction](../.github/skills/frontend-d3/SKILL.md) | `1.0.0` | Charts, SVG editors, keyed joins, coordinate transforms, pan/zoom and accessible gestures |
| [Progressive web apps](../.github/skills/frontend-pwa/SKILL.md) | `1.0.0` | Installation, manifests/icons, offline release caches, deployment scope and safe multi-tab updates |

## Containers, Kubernetes and Infrastructure

| Skill | Version | Use it for |
| --- | --- | --- |
| [Container tooling](../.github/skills/containers-tooling/SKILL.md) | `1.0.1` | Docker Desktop and Podman setup, explicit engine/provider selection, workstation compatibility and troubleshooting |
| [Container images](../.github/skills/containers-images/SKILL.md) | `2.0.0` | Dockerfile authoring, image profiles, build strategy and static auditing |
| [Docker Compose](../.github/skills/containers-docker-compose/SKILL.md) | `1.1.1` | Local stacks, profiles, readiness, storage/network isolation, troubleshooting and workspace-wide audits |
| [Container workflows](../.github/skills/containers-workflows/SKILL.md) | `2.0.0` | Shared local container build and GitOps deployment scripts |
| [Helm charts](../.github/skills/kubernetes-helm/SKILL.md) | `1.0.4` | Chart contracts, values, dependencies, documentation and OCI packaging |
| [File to ConfigMap](../.github/skills/kubernetes-configmap-sync/SKILL.md) | `2.0.0` | Reviewed non-secret JSON, XML or UTF-8 text synchronized into one existing GitOps ConfigMap key |
| [GitOps repository structure](../.github/skills/gitops-repository-structure/SKILL.md) | `1.0.2` | Argo CD Application discovery, ownership and stateful migrations |
| [GitOps Helm upgrades](../.github/skills/gitops-helm-upgrade/SKILL.md) | `1.0.2` | Third-party chart upgrades across desired state, upstream values snapshots, bootstrap pins and inventories |
| [NGINX ingress migration](../.github/skills/kubernetes-nginx-migration/SKILL.md) | `1.0.1` | Parallel controller rollout, compatibility mapping, cutover and rollback |
| [Terraform IaC](../.github/skills/terraform-infrastructure/SKILL.md) | `1.0.4` | Onion-layered deployment roots, local/private child modules, mature external module repositories and safe provisioning/retirement |
| [Azure reporting](../.github/skills/azure-reporting/SKILL.md) | `2.0.0` | Subscription cost by service or resource group, model token usage per deployment and retail prices for cost estimates |
| [OIDC app registration](../.github/skills/identity-oidc-registration/SKILL.md) | `1.0.7` | Entra ID and Google Workspace sign-in registrations, secrets, proxy callbacks and public exposure |
| [UniFi network management](../.github/skills/network-unifi/SKILL.md) | `1.2.0` | Network discovery, VLANs, host networking and performance diagnostics |

## Architecture Patterns

| Skill | Version | Use it for |
| --- | --- | --- |
| [Architecture patterns](../.github/skills/patterns-architecture/SKILL.md) | `1.0.1` | Evidence-backed architecture and namespace profiles, library-suite reviews and language-specific namespace alignment |
| [Modular monolith](../.github/skills/patterns-modular-monolith/SKILL.md) | `1.0.7` | One image with configured API/worker roles, module composition, endpoint gating and supervised lifecycles |
| [Ports and adapters](../.github/skills/patterns-ports-and-adapters/SKILL.md) | `1.1.0` | Application-owned integration contracts, provider substitution, dependency inversion and shared behavioral tests |
| [Architecture review](../.github/skills/patterns-architecture-review/SKILL.md) | `1.0.4` | Evidence-backed architecture smells with proportionate fixes, and realigning code to its components view |

## AI And Retrieval

| Skill | Version | Use it for |
| --- | --- | --- |
| [Edge inference](../.github/skills/ai-edge-inference/SKILL.md) | `1.0.0` | Local/edge model runtime tuning, GPU and host memory budgets, quantization, context, concurrency and reproducible measurements, with separate llama.cpp guidance |
| [Retrieval-augmented generation](../.github/skills/ai-rag/SKILL.md) | `1.0.1` | Language-neutral document RAG, cloud/edge embedding contracts, durable budgets, vector publication, authorized retrieval and evaluation, with optional .NET integration guidance |
| [Speech to text](../.github/skills/speech-to-text/SKILL.md) | `1.0.0` | Authorized audio transcription and English translation, Whisper service requests, timestamps and transcript review |

## .NET

| Skill | Version | Use it for |
| --- | --- | --- |
| [AppHost bootstrapping](../.github/skills/dotnet-apphost/SKILL.md) | `1.0.7` | Thin entry points, configuration/logging ordering, feature registration, endpoints, health, shutdown and process results |
| [Logging](../.github/skills/app-logging/SKILL.md) | `1.0.0` | Cross-language event budgets, request summaries, filtering and privacy with runtime-specific guidance |
| [Dependency injection](../.github/skills/dotnet-dependency-injection/SKILL.md) | `1.0.7` | Lifetimes, provider factories, shared-instance aliases, scopes, disposal and composition validation |
| [Polymorphic configuration](../.github/skills/dotnet-polymorphic-configuration/SKILL.md) | `1.0.6` | Discriminator-based DTO graphs, merged configuration bridges and derived-type startup validation |
| [Background pipelines](../.github/skills/dotnet-background-pipelines/SKILL.md) | `1.0.7` | Bounded channels, backpressure, delivery boundaries, fault supervision and shutdown draining |
| [Cron scheduling](../.github/skills/dotnet-cron-scheduling/SKILL.md) | `1.0.7` | Cronos expressions, time zones, missed occurrences, non-overlap and injected clocks |
| [Leadership election](../.github/skills/dotnet-leadership-election/SKILL.md) | `1.0.6` | Redlock-backed leader lifecycles, safe failover, shared caching integration and replica-aware validation |
| [HTTP integrations](../.github/skills/dotnet-http-integrations/SKILL.md) | `1.0.7` | Outbound clients, authentication, retry safety, timeouts, streaming and fake-handler tests |
| [Web API](../.github/skills/dotnet-webapi/SKILL.md) | `1.2.3` | Thin controllers, TypedResults, DTO services and verified HTTP/OpenAPI contracts |
| [gRPC](../.github/skills/dotnet-grpc/SKILL.md) | `1.0.7` | Protobuf contracts, HTTP/2 clients and servers, stream recovery, acknowledgements and Kubernetes operations |
| [MCP servers](../.github/skills/dotnet-mcp/SKILL.md) | `1.0.8` | Read-only Streamable HTTP tools, registration, contracts and protocol validation |
| [Blazor frontend](../.github/skills/dotnet-blazor/SKILL.md) | `1.0.9` | Render modes, co-hosted WebAssembly clients, cookie authentication and multi-replica frontends |
| [MAUI apps](../.github/skills/dotnet-maui/SKILL.md) | `2.0.0` | Workstation bootstrap, emulators, a Windows development target, platform services, MSAL sign-in, HybridWebView, emulator testing and sideload APK builds |
| [CLI applications](../.github/skills/dotnet-cli/SKILL.md) | `1.0.7` | Command parsing, help/version isolation, configuration precedence, finite jobs and verified process outcomes |
| [EF Core data access](../.github/skills/dotnet-efcore/SKILL.md) | `1.0.8` | Contexts, mappings, query performance, PostgreSQL, transactions, concurrency and safe schema migrations |
| [Redis data access](../.github/skills/dotnet-redis/SKILL.md) | `1.0.7` | Key roles, cache-aside reads, expiry, invalidation, streams and endpoint placement |
| [Exceptions](../.github/skills/dotnet-exceptions/SKILL.md) | `1.1.1` | Throw-site audits and area-specific domain exception types |
| [Cleanup](../.github/skills/dotnet-cleanup/SKILL.md) | `2.0.0` | Source layout, naming and analyzer-driven cleanup |
| [Performance](../.github/skills/dotnet-performance/SKILL.md) | `1.0.2` | Measured hot-path, allocation and parsing improvements |
| [Test platform](../.github/skills/dotnet-test-platform/SKILL.md) | `2.0.0` | Microsoft.Testing.Platform and xUnit v3 configuration and migration |
| [Upgrade](../.github/skills/dotnet-upgrade/SKILL.md) | `1.2.2` | Major-version and NuGet upgrades, release-note-driven improvements, deprecations and compatibility checks |
| [Native AOT](../.github/skills/dotnet-aot/SKILL.md) | `2.0.0` | Native deployment readiness, heuristic source scans, trimming, generated metadata and per-platform validation |
| [Release train](../.github/skills/dotnet-release-train/SKILL.md) | `2.0.0` | Dependency-ordered NuGet updates, releases and consumer propagation |
