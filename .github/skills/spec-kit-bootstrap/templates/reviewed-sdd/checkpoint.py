"""Bind content review to a checked set of local changes before committing."""

from __future__ import annotations

import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

_CHECKS = r"""
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion -lt [version]'7.6' -or $PSVersionTable.PSVersion.PreReleaseLabel) { exit 1 }
$files = @(ConvertFrom-Json -InputObject ([Console]::In.ReadToEnd()))
$skills = $env:CHECKPOINT_SKILLS
. (Join-Path $skills 'repository-privacy/scripts/Find-Pii.ps1') -RepoRoot $PWD.Path
$scan = Invoke-PiiScan -RepoRoot $PWD.Path -SeedFile $SeedFile -ScanFile $files
if ($scan.HighConfidenceHits -or @($scan.Findings | Where-Object Source -eq 'additional-file').Count) { exit 2 }
& (Join-Path $skills 'tooling-pre-commit/scripts/Invoke-PreCommit.ps1') -RepoRoot $PWD.Path -Files $files
exit $LASTEXITCODE
"""


def _git(*args: str) -> str:
    executable = shutil.which("git")
    if not executable:
        sys.exit("Git is required for reviewed checkpoints.")
    command = [executable, "-C", str(Path.cwd()), *args]
    return subprocess.check_output(command, encoding="utf-8").rstrip("\n")  # noqa: S603 - fixed Git operations without a shell


def _check_selection(feature: str, branch: str) -> None:
    if not re.fullmatch(r"specs/[a-zA-Z0-9][a-zA-Z0-9_-]*", feature):
        sys.exit("Expected a single feature under specs.")
    if _git("rev-parse", "--show-prefix") or Path(feature).resolve() != Path.cwd() / feature:
        sys.exit("Run at the repository root with a local feature directory.")
    selection = json.loads(Path(".specify/feature.json").read_text(encoding="utf-8-sig"))
    if selection["feature_directory"] != feature or os.getenv("SPECIFY_FEATURE_DIRECTORY", feature) != feature:
        sys.exit("Feature selection changed. Review the active feature.")
    default = _git("symbolic-ref", "refs/remotes/origin/HEAD")
    if not branch or branch in {"main", "master"} or default == f"refs/remotes/origin/{branch}":
        sys.exit("A non-default feature branch is required.")
    for marker in ("MERGE_HEAD", "CHERRY_PICK_HEAD", "REVERT_HEAD", "rebase-apply", "rebase-merge", "sequencer"):
        if Path(_git("rev-parse", "--git-path", marker)).exists():
            sys.exit("Finish the in-progress Git operation before checkpointing.")


def _check_delivery(feature: str) -> None:
    if _git("status", "--porcelain", "--untracked-files=all"):
        sys.exit("Uncommitted work remains. Review changes and convergence findings.")
    path = f"{feature}/tasks.md"
    tasks = _git("show", f"HEAD:{path}")
    if not re.search(r"(?m)^\s*[-*] \[[xX]\] ", tasks) or re.search(r"(?m)^\s*[-*] \[ \]", tasks):
        sys.exit("Expected completed tasks. Review remaining implementation work.")


def _approved(result: str) -> bool:
    verdict = result.strip()
    if verdict == "review:APPROVED":
        return True
    if len(verdict.splitlines()) != 1 or not verdict.startswith("review:APPROVED: "):
        return False
    reason = verdict.removeprefix("review:APPROVED: ").strip().casefold()
    # A positive explanation may explicitly affirm the absence of blockers.
    text = re.sub(r"\b(?:no|without) (?:unresolved |remaining )?(?:implementation )?blockers?\b", "", reason)
    negative = (
        r"\b(?:approv\w*|block\w*|reject\w*|den\w*|fail\w*|incomplete|unresolved|missing|"
        r"not|no|never|cannot|unable|uncertain|unclear|pending|except|unless|but|however|"
        r"negative|veto\w*|disapprov\w*|invalid|inconsistent|unsafe|declin\w*|refus\w*|"
        r"conditional\w*|if|despite|requires?|needs?|issues?|concerns?|gaps?|errors?)\b|['\u2019]t\b|\?"
    )
    positive = r"\b(?:complete|consistent|ready|meets?|aligns?|aligned|passes|passed|satisfies|valid|verified|ok|sound|covers?)\b"
    return bool(re.search(positive, reason) or (reason.startswith("no ") and not text.strip("."))) and not re.search(negative, text)


def _check_review(phase: str, feature: str, branch: str) -> None:
    if _git("branch", "--show-current") != branch:
        sys.exit("Feature branch changed. Stop and review.")
    mode = os.getenv("REVIEW_MODE", "reviewed")
    if mode not in {"reviewed", "unattended"}:
        sys.exit("Unknown checkpoint mode.")
    if mode == "unattended":
        if os.getenv("REVIEW_AUTHORIZED") != f"{branch}:{feature}":
            sys.exit("Missing run-scoped authorization for unattended local commits.")
        if phase == "spec" and _git("status", "--porcelain", "--untracked-files=all"):
            sys.exit("Unattended delivery requires a clean checkout and committed specification.")
    needs_review = phase in {"delivery", "code"} or (mode == "unattended" and phase in {"plan", "tasks"})
    if needs_review and not _approved(os.getenv("REVIEW_RESULT", "")):
        sys.exit("Review did not approve this phase. Inspect workflow output.")


def _check_draft(feature: str) -> None:
    if os.getenv("REVIEW_MODE") != "unattended" or _git("diff", "--name-only", "HEAD") or _git("diff", "--cached", "--name-only"):
        sys.exit("Recovery requires unattended mode, clean tracked files and an empty index.")
    _git("cat-file", "-e", f"HEAD:{feature}/spec.md")
    drafts = _git("ls-files", "--others", "--exclude-standard", "-z").split("\0")
    if os.getenv("REVIEW_START") == "tasks-review":
        _git("cat-file", "-e", f"HEAD:{feature}/plan.md")
        if drafts != [f"{feature}/tasks.md", ""] or Path(drafts[0]).is_symlink():
            sys.exit("Task recovery requires only the untracked task draft.")
        return
    if f"{feature}/plan.md" not in drafts:
        sys.exit("Expected an untracked plan for fresh review.")
    for path in filter(None, drafts):
        if not path.startswith(feature + "/") or not _planning_path(path.removeprefix(feature + "/"), "plan"):
            sys.exit("Unrelated untracked work prevents plan recovery.")
        if Path(path).is_symlink() or not Path(path).is_file():
            sys.exit("Only regular planning documents may be reviewed.")


def _prerequisites(feature: str) -> None:
    options = json.loads(Path(".specify/init-options.json").read_text(encoding="utf-8-sig"))
    helpers = {
        "sh": ["bash", ".specify/scripts/bash/check-prerequisites.sh"],
        "py": [sys.executable, ".specify/scripts/python/check_prerequisites.py"],
        "ps": ["pwsh", "-NoProfile", "-NonInteractive", "-File", ".specify/scripts/powershell/check-prerequisites.ps1"],
    }
    runtime = options["script"]
    if runtime not in helpers:
        sys.exit("Unsupported Spec Kit helper runtime. Check init-options.json.")
    command = helpers[runtime]
    script = Path(command[-1])
    if not script.is_file() or script.resolve() != Path.cwd() / script:
        sys.exit("Expected a regular project prerequisite script.")
    flags = ["--json", "--require-spec", "--require-tasks", "--include-tasks"]
    if runtime == "ps":
        flags = ["-Json", "-RequireSpec", "-RequireTasks", "-IncludeTasks"]
    output = subprocess.check_output([*command, *flags], encoding="utf-8")  # noqa: S603 - fixed project helper and flags
    result = json.loads(output)
    docs = result["AVAILABLE_DOCS"]
    if Path(result["FEATURE_DIR"]).resolve() != Path.cwd() / feature or not isinstance(docs, list) or "tasks.md" not in docs:
        sys.exit("Prerequisite result does not match the selected feature and tasks.")
    sys.stdout.write(json.dumps({"FEATURE_DIR": result["FEATURE_DIR"], "AVAILABLE_DOCS": docs}))


def _task_verdict(feature: str) -> None:
    result = os.environ["REVIEW_RESULT"].strip()
    if _approved(result):
        sys.stdout.write("approved")
        return
    if not re.fullmatch(r"review:REVISE: [^\r\n]+", result):
        sys.exit("Task review blocked or ambiguous. Resolve manually.")
    files = _candidate_paths("tasks", feature)
    if files != [f"{feature}/tasks.md"] or _snapshot(files) != os.environ["REVIEW_SNAPSHOT"]:
        sys.exit("Only the unchanged reviewed task draft can enter automatic correction.")
    sys.stdout.write("revise")


def _check_correction(feature: str) -> None:
    files = _candidate_paths("tasks", feature)
    if files != [f"{feature}/tasks.md"] or _snapshot(files) == os.environ["REVIEW_SNAPSHOT"]:
        sys.exit("Correction must change only the task draft. Resolve manually.")
    tasks = Path(files[0]).read_text(encoding="utf-8")
    if re.search(r"(?m)^\s*[-*] \[[xX]\]", tasks):
        sys.exit("Task correction cannot mark implementation complete.")


def main() -> None:
    """Fail closed on ambiguous selection, unrelated staging or incomplete review."""
    phase = sys.argv[1]
    feature = os.environ["REVIEW_FEATURE"]
    branch = os.environ["REVIEW_BRANCH"]
    _check_selection(feature, branch)
    _check_review(phase, feature, branch)
    checks = {"prerequisites": _prerequisites, "task-verdict": _task_verdict, "correction": _check_correction}
    if phase in checks:
        checks[phase](feature)
        return
    if phase == "draft":
        _check_draft(feature)
        return
    if phase in {"implementation", "delivery"}:
        _check_delivery(feature)
        return
    if phase.startswith("prepare-"):
        _prepare(phase.removeprefix("prepare-"), feature)
        return
    if phase == "code" or (phase in {"plan", "tasks"} and os.getenv("REVIEW_MODE") == "unattended"):
        _checkpoint(phase, feature, branch)
        return
    _commit_documents(phase, feature, branch)


def _planning_path(relative: str, phase: str) -> bool:
    allowed = {"spec.md"}
    if phase != "spec":
        allowed.update({"plan.md", "research.md", "data-model.md", "quickstart.md"})
    if phase == "tasks":
        allowed.add("tasks.md")
    nested = relative.startswith("checklists/") or (phase != "spec" and relative.startswith("contracts/"))
    openapi = phase in {"plan", "tasks"} and re.fullmatch(r"contracts/[^/]+\.openapi\.yaml", relative)
    return relative in allowed or (nested and relative.endswith(".md")) or bool(openapi)


def _candidate_paths(phase: str, feature: str) -> list[str]:
    if _git("diff", "--cached", "--name-only"):
        sys.exit("Automatic review requires an empty index.")
    tracked = _git("diff", "--name-only", "--no-renames", "-z")
    new = _git("ls-files", "--others", "--exclude-standard", "-z")
    files = sorted(filter(None, (tracked + new).split("\0")))
    required = f"{feature}/{'tasks' if phase == 'code' else phase}.md"
    if required not in files:
        sys.exit("Expected a change to the current phase document.")
    for name in files:
        path = Path(name)
        if not path.is_file() or path.resolve() != Path.cwd() / path or not re.fullmatch(r"[\w./ -]+", name):
            sys.exit("Automatic checkpoints require regular local files with simple names.")
        if phase == "code":
            roots = os.environ["REVIEW_CODE_ROOTS"].split(",")
            relative = name.removeprefix(feature + "/")
            document = relative != name and (relative in {"tasks.md", "quickstart.md"} or relative.startswith("contracts/"))
            document = document and _planning_path(relative, "tasks")
            allowed = document or (path.parts[0] in roots and not path.parts[0].startswith("."))
        else:
            allowed = name.startswith(feature + "/") and _planning_path(name.removeprefix(feature + "/"), phase)
        if not allowed:
            sys.exit("Unexpected changes outside this phase. Review manually.")
    return files


def _snapshot(files: list[str]) -> str:
    digest = hashlib.sha256(_git("rev-parse", "HEAD").encode())
    for name in files:
        path = Path(name)
        digest.update(f"{name}\0{path.stat().st_mode}\0".encode())
        digest.update(hashlib.sha256(path.read_bytes()).digest())
    return digest.hexdigest()


def _prepare(phase: str, feature: str) -> None:
    files = _candidate_paths(phase, feature)
    before = _snapshot(files)
    pwsh = shutil.which("pwsh")
    if not pwsh:
        sys.exit("PowerShell 7.6 or later is required.")
    result = subprocess.run(  # noqa: S603 - fixed command; filenames are JSON on stdin
        [pwsh, "-NoProfile", "-NonInteractive", "-Command", _CHECKS],
        env={**os.environ, "CHECKPOINT_SKILLS": str(Path(__file__).resolve().parents[3])},
        input=json.dumps(files),
        text=True,
        capture_output=True,
        check=False,
    )
    if result.returncode or before != _snapshot(_candidate_paths(phase, feature)):
        sys.exit("Privacy or formatting checks failed or changed files. Inspect locally before review.")
    sys.stdout.write(json.dumps({"snapshot": before, "files": files}))


def _checkpoint(phase: str, feature: str, branch: str) -> None:
    files = _candidate_paths(phase, feature)
    expected = os.environ["REVIEW_SNAPSHOT"].removeprefix("snapshot:")
    if _snapshot(files) != expected:
        sys.exit("Reviewed content changed. Repeat checks and review.")
    if phase == "code":
        tasks = f"{feature}/tasks.md"
        previous = _git("show", f"HEAD:{tasks}")
        current = Path(tasks).read_text(encoding="utf-8")
        if files == [tasks] or current.count("[ ]") >= previous.count("[ ]"):
            sys.exit("Implementation must complete tasks alongside their changes.")
    _git("add", "--", *files)
    staged = _git("diff", "--cached", "--name-only", "--no-renames", "-z").split("\0")
    if sorted(filter(None, staged)) != files or _snapshot(files) != expected:
        sys.exit("Staging differs from review. Inspect the index.")
    _git("diff", "--cached", "--check")
    _check_selection(feature, branch)
    _check_review(phase, feature, branch)
    for role in ("AUTHOR", "COMMITTER"):
        identity = _git("var", f"GIT_{role}_IDENT").rsplit(" ", 2)[0]
        if hashlib.sha256(identity.encode()).hexdigest() != os.environ["REVIEW_IDENTITY_SHA256"]:
            sys.exit("Git identity changed. Review before committing.")
    if phase == "code":
        _git("commit", "-m", f"feat: advance {Path(feature).name} implementation")
        sys.stdout.write("more" if re.search(r"(?m)^\s*[-*] \[ \]", current) else "done")
    else:
        _git("commit", "-m", f"docs(spec): checkpoint reviewed {phase} for {Path(feature).name}")


def _commit_documents(phase: str, feature: str, branch: str) -> None:
    required = {"spec": "spec.md", "plan": "plan.md", "tasks": "tasks.md"}[phase]
    paths = _git("diff", "--cached", "--no-renames", "--name-only", "-z").split("\0")
    for name in filter(None, paths):
        relative = name.removeprefix(feature + "/")
        if relative == name or not _planning_path(relative, phase):
            sys.exit("Unrelated staged change. Review the index before retrying.")
        if not Path(name).is_file() or Path(name).is_symlink():
            sys.exit("Only regular planning documents may be committed.")

    scope = "." if os.getenv("REVIEW_MODE") == "unattended" else feature
    if _git("diff", "--name-only", "--", scope) or _git("ls-files", "--others", "--exclude-standard", "--", scope):
        sys.exit("Unreviewed changes remain. Review and stage explicitly.")
    if not _git("ls-files", "--", f"{feature}/{required}"):
        sys.exit("Required phase artifact is missing from the index.")
    _git("diff", "--cached", "--check")
    if _git("branch", "--show-current") != branch:
        sys.exit("Feature branch changed. Stop and review.")
    if paths[0]:
        _git("var", "GIT_AUTHOR_IDENT")
        _git("var", "GIT_COMMITTER_IDENT")
        _git("commit", "-m", f"docs(spec): checkpoint reviewed {phase} for {Path(feature).name}")


if __name__ == "__main__":
    main()
