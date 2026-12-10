# Composition Assessment and Validation

Use this procedure to trace a host, define its supported module/role matrix and verify composition,
lifecycle and boundary enforcement. The [entry point](../SKILL.md) defines scope and authorities.

## Workflow

### 1. Trace the Existing Host

1. Read repository notes, relevant ADRs and the worktree. Trace the actual entrypoint, composition
   root, configuration binding/validation, feature parsing, module registration, hosted dispatch,
   endpoint mapping and shutdown. Separate documentation intent from executed code.
2. Trace the canonical Dockerfile through publish and entrypoint. Identify the artifact that each
   runtime role consumes; distinguish Debug stages or platform variants from separate purpose-built
   products. Check role selection is runtime configuration/arguments, not a hidden rebuild switch.
3. Inventory shared services, assembly scanning, controllers, minimal APIs, hubs, frontend/MCP
   surfaces, worker implementations, finite jobs and health registrations. Find what actually
   enforces each gate; registering a service or naming a feature does not gate its endpoints.
4. Follow the existing shared hosting helpers before adding a custom dispatcher or feature flag
   abstraction. Record their empty/unknown selection, overlap, duplicates, completion, cancellation
   and exception semantics; do not assume every application uses the same mechanism.
5. Map compile-time references and actual cross-module calls using the [composition reference's](composition.md#layered-boundaries-and-dependency-direction)
   layered-boundary procedure. Distinguish logical layers, physical tiers and ports/adapters;
   do not infer architectural enforcement from folders or interface names.

### 2. Define the Module and Runtime Role Matrix

For every affected role, record:

| Selection | Required modules/dependencies | Exposed surfaces | Work and ownership | Lifecycle | Health and resources |
| --- | --- | --- | --- | --- | --- |

Separate three axes:

- **Module:** a capability with owned implementation/contracts and declared dependencies.
- **Role:** a supported composition of capabilities in one process using the shared image.
- **Replica ownership:** every replica, a queue/partition consumer, or a distributed singleton.

Enabling one worker in one process does not guarantee one execution across replicas. Different
processes sharing an image do not share in-memory channels, caches or locks.

Confirm ambiguous choices: default/empty selection, supported combinations, implicit prerequisites,
run-once versus daemon behavior and required readiness. Avoid inventing a fleet-wide role registry
when an application's existing validated feature set or small startup-mode branch is sufficient.

### 3. Compose Without Accidental Coupling

1. Keep `Program` wiring-only and split registration into focused module/feature methods. Register
   only active execution paths and needed shared prerequisites; deduplicate cross-cutting
   infrastructure. Keep module business logic out of the composition root.
2. Validate the effective startup selection and its dependencies before launching work. Normalize
   only according to the established contract, reject unknown/unsupported selections explicitly,
   and avoid permissive defaults that turn a typo into a role doing nothing or everything.
3. Wire service registration, controller discovery, OpenAPI and endpoint mapping consistently.
   Single-assembly controller discovery can expose a feature controller whose dependencies were
   never registered; hiding the menu or documentation is not sufficient.
4. Define dependencies at module boundaries and reuse contracts/services rather than reaching into
   another module's private implementation or database mappings. Share process infrastructure, not
   a global service locator. Avoid interfaces/events or a plugin framework for speculative reuse.
5. Configure each role with only its required external access and capabilities. A common artifact
   may contain inactive assemblies; runtime gates are not a hard security or dependency-isolation
   boundary. Keep browser-delivered code and credentials separate.

### 4. Wire Lifecycle and Operations

Apply the [lifecycle reference](lifecycle-and-operations.md) before combining work:

- Preserve concurrent worker supervision, propagated cancellation and awaited cleanup.
- Decide what a finite job's success/failure means for the host and process exit status.
- Do not let a run-once feature stop unrelated API/worker roles accidentally.
- Keep role-specific readiness separate from process liveness and leadership contention.
- Use the existing distributed ownership helper only for work that actually needs singleton
  ownership; leadership must not prevent healthy standby HTTP/probe service.
- Keep schema changes in a dedicated external migration role/step, ordered before normal rollout,
  not an unconditionally started worker in every replica.

Reuse the existing image/Dockerfile and deployment tooling. Role-specific configuration, resources,
probes, commands and workload type may differ without a different image. Do not publish/deploy
anything merely to demonstrate this structure.

### 5. Validate the Supported Compositions

With approval, run the smallest checks proving the affected role contract:

1. Parse and validate valid, duplicate, empty, unknown and incompatible selections.
2. Build a validated service provider for each supported affected composition, including disabled
   modules and optional infrastructure. Detect dependencies resolved only by constructors,
   middleware, scanning or static initializers.
3. Verify actual route/API Explorer/OpenAPI presence and absence, not only attribute declarations.
   Disabled feature routes should be unavailable without dependency-activation failures.
4. Verify exactly one launch per intended implementation, supported combined startup, finite
   completion, faults, host cancellation, cleanup and actual process exit code.
5. Confirm health checks use the role's required dependencies and lifecycle. Test healthy idle
   workers and standby leadership separately from stuck/unavailable required work.
6. If container validation is authorized, verify the same immutable image digest in each role;
   check startup/progress/shutdown as well as health. Use fake external dependencies or isolated
   fixtures unless live access is separately approved.
7. Verify affected dependency rules, including transitive package leakage and forbidden internal
   access. Project/assembly checks prove only their level of enforcement; a single assembly also
   needs symbol/namespace checks or explicit review of cross-module calls.

Report implementation, selected/supported roles, boundary enforcement, exact validation and
unverified live behavior. “One image builds” is not proof that all role combinations work.
Record intentionally deferred architectural work where its owner will find it.
