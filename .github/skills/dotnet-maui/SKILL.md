---
name: dotnet-maui
description: 'Bootstrap developer workstations for, create, extend and troubleshoot .NET MAUI apps: SDK-band workloads, JDK, Android SDK and emulators, a Windows development target, platform service registration, MSAL sign-in, HybridWebView pages, Android WorkManager background work, emulator and device testing, sideload APKs and Android CI builds. Use when setting up a MAUI machine, adding a platform target, wiring platform services, sign-in or background work, or when a MAUI build, deployment or Android run fails.'
compatibility: 'Workstation bootstrap covers Windows with Visual Studio 2026 or VS Code. Android builds also run on Linux and macOS; the Windows target builds only on Windows.'
---

# .NET MAUI

Before running bundled PowerShell scripts, follow the [runtime preflight](../skill-library/references/powershell-runtime.md).

Set up a workstation, choose where to debug and keep platform code behind platform-neutral
contracts, so most development happens without a phone. Verify current tooling versions while
working; MAUI, Android and workload guidance changes with each .NET release.

## Authorities

- [C# instructions](../../instructions/dotnet.csharp.instructions.md) own types, DI, cancellation,
  time and logging. [.NET instructions](../../instructions/dotnet.instructions.md) own solution,
  SDK and target-framework structure.
- [Configuration instructions](../../instructions/dotnet.configuration.instructions.md) own options
  binding and secrets. [Testing instructions](../../instructions/dotnet.testing.instructions.md) and
  the [test platform skill](../dotnet-test-platform/SKILL.md) own test projects and approval.
- [Dependency injection](../dotnet-dependency-injection/SKILL.md) owns lifetimes and optional
  dependencies. [GitHub Actions workflows](../github-actions-workflows/SKILL.md) owns the shared
  Android build workflow.
- The application repository's own instructions own its product platforms, application ID, minimum
  API level, permissions and privacy rules.

## Workflow

1. **Establish the SDK and platform context.** Use the
   [context inventory](references/platform-development.md#1-establish-the-context) before choosing
   workloads or changing targets.
2. **Bootstrap only the needed tooling.** Follow the
   [workstation bootstrap](references/workstation-bootstrap.md) for SDK-band workloads, JDK,
   Android SDK, emulator and IDE verification. Its installation sequence and approval boundary
   apply before downloading tools.
3. **Choose the cheapest representative target.** Apply the
   [debugging-target decision](references/platform-development.md#3-choose-where-to-debug), including
   device-management and minimum-API constraints. Use the
   [Windows target procedure](references/platform-development.md#4-add-a-windows-development-target)
   when Android is the product platform but platform-neutral development benefits from Windows.
4. **Compose the application boundary.** Apply
   [platform service composition](references/platform-development.md#5-compose-platform-services);
   load [Android app construction](references/android-app-construction.md) for sign-in, on-device
   settings, HybridWebView threading/permissions and Shell pages.
5. **Add durable Android work only when needed.** Follow
   [background work](references/background-work.md) for compatible packages, worker naming,
   replacement triggers and incremental media checkpoints.
6. **Build a shareable artifact through the reviewed helper.** Follow the
   [sideload APK procedure](references/platform-development.md#7-build-sideload-apks) for local and CI
   signing, version codes, Debug assembly embedding and artifact verification.
7. **Validate each relevant platform with approval.** Use the
   [validation sequence](references/platform-development.md#8-validate) and
   [emulator testing](references/emulator-testing.md). For a failure, consult the
   [symptom table](references/platform-development.md#troubleshooting) rather than changing shared
   workstation settings or signing behavior speculatively.

## Maintaining This Skill

- Each .NET major: recheck workload IDs, whether the Windows target still needs no `maui-windows`
  workload, template files, minimum Windows versions and the `-t:Run` deployment target.
- Recheck the JDK version recommended by the .NET for Android and MAUI installation pages, which
  have disagreed.
- Recheck the VS Code .NET MAUI extension commands and the Android emulator system image names.
- Each MAUI or WorkManager release: recheck which `Xamarin.AndroidX.Work.Runtime` release fits MAUI's
  AndroidX ranges, and whether WorkManager still reconciles jobs on cold start as described.
- When the shared Android workflow's inputs change, recheck the CI half of the sideload APK section;
  keep the script's and the workflow's version-code schemes identical.
