"""Commit only reviewed, staged planning artifacts from the selected feature."""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path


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


def main() -> None:
    """Fail closed on ambiguous selection, unrelated staging or incomplete review."""
    phase = sys.argv[1]
    feature = os.environ["REVIEW_FEATURE"]
    branch = os.environ["REVIEW_BRANCH"]
    _check_selection(feature, branch)

    required = {"spec": "spec.md", "plan": "plan.md", "tasks": "tasks.md"}[phase]
    allowed = {"spec.md"}
    if phase != "spec":
        allowed.update({"plan.md", "research.md", "data-model.md", "quickstart.md"})
    if phase == "tasks":
        allowed.add("tasks.md")
    paths = _git("diff", "--cached", "--no-renames", "--name-only", "-z").split("\0")
    for name in filter(None, paths):
        relative = name.removeprefix(feature + "/")
        nested = relative.startswith("checklists/") or (phase != "spec" and relative.startswith("contracts/"))
        openapi = phase in {"plan", "tasks"} and re.fullmatch(r"contracts/[^/]+\.openapi\.yaml", relative)
        if relative == name or not (relative in allowed or (nested and name.endswith(".md")) or openapi):
            sys.exit("Unrelated staged change. Review the index before retrying.")
        if not Path(name).is_file() or Path(name).is_symlink():
            sys.exit("Only regular planning documents may be committed.")

    if _git("diff", "--name-only", "--", feature) or _git("ls-files", "--others", "--exclude-standard", "--", feature):
        sys.exit("Unreviewed feature changes remain. Review and stage explicitly.")
    if not _git("ls-files", "--", f"{feature}/{required}"):
        sys.exit("Required phase artifact is missing from the index.")
    _git("diff", "--cached", "--check")
    if _git("branch", "--show-current") != branch:
        sys.exit("Feature branch changed. Stop and review.")
    if paths[0]:
        _git("commit", "-m", f"docs(spec): checkpoint reviewed {phase} for {Path(feature).name}")


if __name__ == "__main__":
    main()
