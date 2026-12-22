"""Exercise reviewed checkpoints in isolated repositories."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

import pytest

SCRIPT = Path(__file__).resolve().parents[3] / "templates/reviewed-sdd/checkpoint.py"
FEATURE = "specs/001-example"


def git(root: Path, *args: str) -> str:
    return subprocess.check_output(["git", "-C", str(root), *args], text=True).strip()  # noqa: S603, S607 - synthetic fixture arguments


@pytest.fixture
def repo(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> Path:
    monkeypatch.setenv("HOME", str(tmp_path))
    monkeypatch.setenv("GIT_CONFIG_NOSYSTEM", "1")
    monkeypatch.setenv("REVIEW_BRANCH", "example-work")
    monkeypatch.setenv("REVIEW_FEATURE", FEATURE)
    monkeypatch.delenv("SPECIFY_FEATURE_DIRECTORY", raising=False)
    git(tmp_path, "init", "-b", "example-work")
    git(tmp_path, "config", "user.name", "Example")
    git(tmp_path, "config", "user.email", "author@example.com")
    git(tmp_path, "symbolic-ref", "refs/remotes/origin/HEAD", "refs/remotes/origin/trunk")
    (tmp_path / ".specify").mkdir()
    (tmp_path / ".specify/feature.json").write_text('{"feature_directory":"specs/001-example"}', encoding="utf-8")
    (tmp_path / FEATURE).mkdir(parents=True)
    (tmp_path / FEATURE / "spec.md").write_text("Reviewed\n", encoding="utf-8")
    git(tmp_path, "add", FEATURE)
    return tmp_path


def checkpoint(repo: Path, phase: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run([sys.executable, str(SCRIPT), phase], cwd=repo, text=True, capture_output=True, check=False)  # noqa: S603 - test script


def test_commits_each_review_once(repo: Path) -> None:
    for phase in ("spec", "plan", "tasks"):
        path = f"{FEATURE}/{phase}.md"
        (repo / path).write_text("Reviewed\n", encoding="utf-8")
        git(repo, "add", path)
        result = checkpoint(repo, phase)
        assert result.returncode == 0, result.stderr
        assert git(repo, "show", "--format=", "--name-only", "HEAD") == path
        head = git(repo, "rev-parse", "HEAD")
        assert checkpoint(repo, phase).returncode == 0
        assert git(repo, "rev-parse", "HEAD") == head


@pytest.mark.parametrize("phase", ["plan", "tasks"])
def test_commits_reviewed_openapi_with_design(repo: Path, phase: str) -> None:
    contract = f"{FEATURE}/contracts/example.openapi.yaml"
    (repo / contract).parent.mkdir()
    (repo / contract).write_text("openapi: 3.1.0\n", encoding="utf-8")
    (repo / FEATURE / f"{phase}.md").write_text("Reviewed\n", encoding="utf-8")
    git(repo, "add", FEATURE)

    result = checkpoint(repo, phase)

    assert result.returncode == 0, result.stderr
    assert contract in git(repo, "ls-tree", "-r", "--name-only", "HEAD").splitlines()


@pytest.mark.parametrize(
    ("phase", "path"),
    [
        ("spec", "contracts/example.openapi.yaml"),
        ("plan", "contracts/example.yaml"),
        ("tasks", "contracts/nested/example.openapi.yaml"),
        ("plan", "example.openapi.yaml"),
    ],
)
def test_rejects_yaml_outside_reviewed_contract_scope(repo: Path, phase: str, path: str) -> None:
    target = repo / FEATURE / path
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text("openapi: 3.1.0\n", encoding="utf-8")
    (repo / FEATURE / f"{phase}.md").write_text("Reviewed\n", encoding="utf-8")
    git(repo, "add", FEATURE)
    before = git(repo, "write-tree")

    result = checkpoint(repo, phase)

    assert result.returncode == 1
    assert "Unrelated staged change" in result.stderr
    assert git(repo, "write-tree") == before
    assert git(repo, "rev-list", "--all") == ""


@pytest.mark.parametrize("case", ["other", "selection", "branch", "default", "unstaged", "missing"])
def test_refusal_preserves_index(repo: Path, monkeypatch: pytest.MonkeyPatch, case: str) -> None:
    if case == "other":
        git(repo, "add", ".specify")
    elif case == "selection":
        monkeypatch.setenv("SPECIFY_FEATURE_DIRECTORY", "specs/002-other")
    elif case == "branch":
        monkeypatch.setenv("REVIEW_BRANCH", "other")
    elif case == "default":
        git(repo, "symbolic-ref", "refs/remotes/origin/HEAD", "refs/remotes/origin/example-work")
    elif case == "unstaged":
        (repo / FEATURE / "spec.md").write_text("Changed\n", encoding="utf-8")
    before = git(repo, "write-tree")

    result = checkpoint(repo, "plan" if case == "missing" else "spec")

    assert result.returncode != 0
    assert result.stderr
    assert git(repo, "write-tree") == before
    assert git(repo, "rev-list", "--all") == ""
