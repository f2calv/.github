# Repository Release Cycle

Use this dependency-ordered procedure after the [upfront decisions](../SKILL.md#upfront-decisions)
have established scope and authorization.

## Repository Order

The [producer/consumer example](../examples/producer-consumer.md) demonstrates Debug/Release graphs
and partial-publication recovery in a synthetic laboratory; it grants no publication permission.

Build the order from the actual package graph: a repository moves only after every package it
consumes is published. The waves below are the general shape; the
[real-world example](real-world-example.md) shows one concrete train.

- **Tooling wave** — release first whenever these repositories have unreleased commits, because every
  later pull request runs on them.
  - GitHub Action repositories, in dependency order: an Action consumed by another Action or by a
    reusable workflow is released before its consumer.
    - Consumers pin floating majors (`@v1`, `@v2`), so a release takes effect fleet-wide when the
      alias moves. Confirm that pending commits are non-breaking for that major; a breaking change
      needs a new major and consumer updates instead.
  - Helm chart repositories. Release a shared chart before any chart that bundles it, and bump the
    bundled dependency in the same pull request. After publication, update every GitOps pin that
    references the chart directly. Application charts that bundle it move in their own
    repository's wave.
  - The customization repository is merged **last of the whole train**, so lessons learned while
    running the train land in its skills and instructions within the same pull request.
- **Base library** — the shared library every other package builds on, whenever its packages need
  updating.
  - Update external packages and the shared source.
  - Validate every packable project.
  - Merge and release it.
  - Verify the released packages through NuGet restores, using the public-workflow fallback below
    when a local mirror lags.
- **Direct consumers** — libraries and tools that depend only on the base library.
- **Second-level libraries** — packages that consume a direct consumer, such as a domain API built on
  a shared cloud-integration library.
- **Platform packages** — contracts and clients published by service repositories, in their own
  dependency order.
- **Application repositories** — do these last, after every package they consume is available.
  - Update all newly released internal packages together.
  - Validate the complete application rather than publishing another NuGet package unless that
    repository explicitly produces one.
  - Include private application consumers discovered in the current workspace, but never publish
    private repository names or topology in a public skill, issue or pull request.

Repositories at the same level do not depend on one another. Process them sequentially unless the
user explicitly asks for parallel sessions.

## Repeat For Each Repository

- **Inspect**
  - Read the repository instructions and documented package holds first.
    If a hold contradicts an already-shipped major, inspect the existing platform references and
    adaptations before proposing a downgrade. Ask which policy is intended, validate the affected
    platform and remove a stale hold only with approval.
  - Fetch the default branch and inspect the current branch, worktree, existing pull request, and
    open Dependabot pull requests.
    - If an Action repository's tag fetch rejects a moved floating alias, inspect the remote target,
      then refresh only that exact local `vMAJOR` or `vMAJOR.MINOR` ref with an explicit `+` fetch
      refspec and retry the full fetch. Never force-refresh immutable version tags or use a broad
      tag wildcard.
  - Before releasing a producer, verify every consumer's Release graph through the
    [repository preparation checks](release-decisions-and-rollouts.md#repository-preparation).
  - Preserve unrelated work. Do not create another branch or pull request when the current one is
    already the correct release branch.
  - Fold in-scope Dependabot updates into the repository's release pull request, including major
    updates, subject to the agreed arrival cutoff. Close only updates confirmed incorporated using
    the [Dependabot refresh procedure](../../github-issues-and-pull-requests/SKILL.md#create-a-pull-request).
    GitHub Actions majors are usually safe; NuGet and other runtime majors still need the normal
    validation. Keep only documented holds, and any
    major update that fails validation, out of the release. Never close, merge, fold in or modify a
    pull request opened by a third-party contributor.
  - For a first package release, complete those preparation checks for publishing setup too.
- **Update packages**
  - Update all active stable versions in `Directory.Packages.props`, not only internal packages,
    unless the user requests `packages=internal`.
  - Preserve conditions, exact holds, and major ceilings from repository instructions.
  - Keep package families aligned where they share a release line.
  - Update an internal package only to a version already verified on NuGet. Never predict the next
    version and use that prediction downstream.
- **Validate locally**
  - Ask once for authorization to run the train's builds and tests; do not ask again for every
    repository while that scope remains unchanged.
  - Use the [native test-platform commands](../../dotnet-test-platform/SKILL.md#command-syntax)
    from the target repository; absolute project paths do not select its runner.
  - Select the actual configuration-specific solutions explicitly; bare `dotnet build` is ambiguous
    when both exist. Restore and build Debug for local `ProjectReference` paths and Release for
    published `PackageReference` paths.
  - Retain current-head native logs with source revision, dirty-diff or source hashes, solution,
    configuration, SDK, dependency graph, command and exit status. Check source stability across
    execution; a changed source requires renewed affected validation. Linked-source harnesses,
    substitute assemblies and interrupted copy/build/lint diagnostics never certify the real
    solution, even when a diagnostic subset passes.
  - Credential-free/offline fixtures restrict service access, not package resolution. Use approved
    configured feeds unless downloads are explicitly prohibited; a cache miss is not evidence that
    a registry is unavailable.
  - For missing restored assets or locked package DLLs, record paths, timing and observed failures
    as interference evidence without guessing the writer. Prefer an owned, short process-local
    `NUGET_PACKAGES` cache to shared cleanup or process termination. Preflight disk space against
    package/output footprint, retain only active verification caches, and remove only owned inactive
    caches after their processes finish. Follow shared-output coordination in the .NET instructions.
  - Audit the Release dependency graph too. For `dotnet list package --vulnerable --include-transitive`,
    set the process environment's `Configuration=Release`; the solution filename does not select
    conditional references, and default Debug evaluation can disagree with restored Release assets.
  - Run the repository's lint command and all relevant unit tests.
  - Run integration tests when authorized and their dependencies are available.
    - Classify by actual dependencies, not the Integration trait alone. Include explicitly reviewed
      offline in-process host contracts; broad CI exclusions can hide shared-worker registration
      regressions. Keep live, credentialed and mutating cases separately gated.
    - Classify failures caused by unavailable external services, credentials, market hours, or local
      infrastructure separately from code regressions.
    - Do not expand the release into speculative repairs for retired or offline providers. Record a
      durable skip/TODO when the test can no longer run.
  - Fix build, analyzer, packaging, and deterministic test failures before continuing.
- **Review the READMEs against the release**
  - Compare the root and every packable project's README with the full diff and evaluated package
    graph before opening the pull request. Follow the
    [release documentation checklist](release-decisions-and-rollouts.md#release-documentation),
    including migration notes and fulfilled publication caveats.
- **Commit and open the pull request**
  - Follow the normal auto-commit and auto-push switches; the skill grants no extra Git permission.
  - For public repositories, run the privacy scan before committing.
  - Use conventional commits and keep unrelated changes separate.
  - Before every authorized push, automatically perform the
    [unpushed attribution cleanup](../SKILL.md#unpushed-attribution-cleanup), including on resume and after
    adding commits. Do not wait for a separate cleanup request.
  - Push the branch and create or update one pull request covering the full branch diff.
  - Link an existing issue when relevant. Never create an issue solely because a pull-request
    template asks for one.
  - Apply accurate labels and assign the authenticated user.
- **Review and merge**
  - Inspect expected analysis setup before opening the pull request. Enable missing CodeQL only
    with explicit setting-change approval, and require analysis on the release head rather than
    its initial default-branch scan. Do not dispatch a dynamic workflow that has no dispatch trigger.
  - Budget for newly analyzed source when promoting Debug-only features to Release; the first real
    analysis can expose previously hidden fixture, regex and complexity findings.
  - For a large or breaking pull request, complete the
    [release-version decision](release-decisions-and-rollouts.md#release-version-decision)
    using the upfront approval or delegation. Ask again only when it does not cover the change;
    auto-merge alone is not a version decision.
  - Wait for every required check on the current head SHA.
  - Resolve critical/high GitHub security and SonarQube findings, plus any lower finding that fails a
    required check or quality gate.
  - Treat missing expected build, test, or Sonar checks as a CI coverage gap, not a passing result.
  - Use the merge method and blocked-merge procedure in the shared workflow instructions; do not
    silently switch to squash or rebase when regular merge is unavailable.
  - When a ruleset requires branches to be up to date and the pull request is behind, update it with
    `gh pr update-branch`, which merges the base server-side, then wait for the checks on the new
    head. Never rebase or force-push a published release branch for this.
  - Merge only after the user authorizes it or an active auto-merge instruction covers it.
- **Verify the release**
  - Once the pull request reports `MERGED`, and never earlier, switch the local checkout to the
    default branch, fast-forward from origin, and delete the merged local branch when no other
    worktree owns it.
  - Wait for default-branch CI and the immutable GitHub release tag. Select the run by the merge
    commit SHA (`gh run list --commit <sha>`), not by the latest run on the branch, which may still
    be the previous push.
  - When manual post-merge analysis is in scope, verify that exact merge revision's default-branch
    SonarQube gate independently of CI and publication. PR new-code analysis can miss issues included
    by the default branch's previous-version baseline. Establish actual profile/baseline changes and confirm the original
    blocking issues are fixed, not merely outside a newer scope. Repair published failures through
    separately gated patches; never rewrite immutable tags.
  - A waiver of manual post-merge validation does not remove automatic gates or release-job
    dependencies. Inspect the actual release fan-in, clarify authorization before changing CI, and
    report any unchanged blocker to publication; never bypass it or claim it passed.
  - For an Action repository, confirm the floating major tag now dereferences to the release commit
    (`git ls-remote --tags origin 'v1^{}'`).
  - Derive the released version from the tag; do not infer it from GitVersion output or a pull-request
    prerelease version.
  - If the repository publishes NuGet packages, verify every expected package ID at that exact
    version before continuing downstream, following
    [package publication verification](release-decisions-and-rollouts.md#package-publication-verification).
  - For application images and charts, apply the
    [OCI verification procedure](release-decisions-and-rollouts.md#oci-publication-verification) and
    verify the published chart's effective image selection, not only its metadata. An umbrella
    `appVersion` does not supply a dependency's image tag; honor documented explicit-tag requirements.
  - If the repository publishes no packages, continue once its merge and artifact checks are complete.
  - For a .NET Kubernetes application, follow the upfront
    [clean-semver workload rollout decision](release-decisions-and-rollouts.md#clean-semver-workload-rollouts) after verifying its release.
    Publication alone does not establish that the released version has been deployed.
- **Update documentation downstream**
  - Apply the same [release documentation checklist](release-decisions-and-rollouts.md#release-documentation)
    in every consumer's pull request after its upstream publication is verified.
