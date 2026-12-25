"""Exercise reviewed checkpoints in isolated repositories."""

from __future__ import annotations

import hashlib
import runpy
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


@pytest.mark.parametrize(
    "reply",
    ["APPROVED: ", "APPROVED: not ready", "APPROVED: ok but missing coverage", "APPROVED: ok\nBLOCKED", "APPROVED: rejected"],
)
def test_ambiguous_verdict_does_not_authorize_commit(reply: str) -> None:
    assert not runpy.run_path(str(SCRIPT))["_approved"](f"review:{reply}")


def test_positive_verdict_distinguishes_absent_from_present_blockers() -> None:
    approved = runpy.run_path(str(SCRIPT))["_approved"]
    assert approved("review:APPROVED: The artifacts are consistent without unresolved implementation blockers.\n\n")
    assert not approved("review:APPROVED: The artifacts are consistent with unresolved implementation blockers.")


def test_unattended_requires_clean_start_and_exact_review(repo: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    git(repo, "add", ".specify")
    monkeypatch.setenv("REVIEW_MODE", "unattended")
    monkeypatch.setenv("REVIEW_AUTHORIZED", f"example-work:{FEATURE}")
    assert checkpoint(repo, "spec").returncode != 0
    git(repo, "commit", "-m", "Agreed specification")
    assert checkpoint(repo, "spec").returncode == 0
    (repo / FEATURE / "plan.md").write_text("Design\n", encoding="utf-8")
    monkeypatch.chdir(repo)
    snapshot = runpy.run_path(str(SCRIPT))["_snapshot"]([f"{FEATURE}/plan.md"])
    monkeypatch.setenv("REVIEW_SNAPSHOT", f"snapshot:{snapshot}")
    monkeypatch.setenv("REVIEW_IDENTITY_SHA256", hashlib.sha256(b"Example <author@example.com>").hexdigest())
    monkeypatch.setenv("REVIEW_RESULT", "review:NOT APPROVED")
    assert checkpoint(repo, "plan").returncode != 0
    monkeypatch.setenv("REVIEW_RESULT", "review:APPROVED: The design is complete, with no unresolved blockers.\n")
    (repo / FEATURE / "plan.md").write_text("Changed\n", encoding="utf-8")
    assert checkpoint(repo, "plan").returncode != 0
    assert not git(repo, "diff", "--cached", "--name-only")
    (repo / FEATURE / "plan.md").write_text("Design\n", encoding="utf-8")
    assert checkpoint(repo, "plan").returncode == 0
    assert git(repo, "show", "--format=", "--name-only", "HEAD") == f"{FEATURE}/plan.md"


def test_code_checkpoint_limits_scope_and_commits_progress(repo: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    tasks = f"{FEATURE}/tasks.md"
    (repo / tasks).write_text("- [ ] T001 First\n- [ ] T002 Next\n", encoding="utf-8")
    git(repo, "add", ".specify", FEATURE)
    git(repo, "commit", "-m", "Agreed tasks")
    monkeypatch.chdir(repo)
    monkeypatch.setenv("REVIEW_CODE_ROOTS", "src")
    monkeypatch.setenv("REVIEW_IDENTITY_SHA256", hashlib.sha256(b"Example <author@example.com>").hexdigest())
    monkeypatch.setenv("REVIEW_RESULT", "review:APPROVED")
    (repo / tasks).write_text("- [x] T001 First\n- [ ] T002 Next\n", encoding="utf-8")
    (repo / "src").mkdir()
    (repo / "src/example.txt").write_text("First\n", encoding="utf-8")
    snapshot = runpy.run_path(str(SCRIPT))["_snapshot"]([tasks, "src/example.txt"])
    monkeypatch.setenv("REVIEW_SNAPSHOT", f"snapshot:{snapshot}")
    other = repo / "unrelated.txt"
    other.touch()
    assert checkpoint(repo, "code").returncode != 0
    assert not git(repo, "diff", "--cached", "--name-only")
    other.unlink()
    result = checkpoint(repo, "code")
    assert result.returncode == 0, result.stderr
    assert result.stdout == "more"
    assert git(repo, "show", "--format=", "--name-only", "HEAD").splitlines() == [tasks, "src/example.txt"]
    quickstart = f"{FEATURE}/quickstart.md"
    (repo / quickstart).write_text("Walkthrough\n", encoding="utf-8")
    (repo / tasks).write_text("- [x] T001 First\n- [x] T002 Next\n", encoding="utf-8")
    snapshot = runpy.run_path(str(SCRIPT))["_snapshot"]([quickstart, tasks])
    monkeypatch.setenv("REVIEW_SNAPSHOT", f"snapshot:{snapshot}")
    result = checkpoint(repo, "code")
    assert result.returncode == 0, result.stderr
    assert result.stdout == "done"


def test_recovery_only_reviews_unstaged_plan_documents(repo: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    git(repo, "add", ".specify")
    git(repo, "commit", "-m", "Agreed specification")
    monkeypatch.setenv("REVIEW_MODE", "unattended")
    monkeypatch.setenv("REVIEW_AUTHORIZED", f"example-work:{FEATURE}")
    assert checkpoint(repo, "draft").returncode != 0
    (repo / FEATURE / "plan.md").write_text("Design\n", encoding="utf-8")
    assert checkpoint(repo, "draft").returncode == 0
    (repo / "other.md").write_text("Unrelated\n", encoding="utf-8")
    assert checkpoint(repo, "draft").returncode != 0
    git(repo, "add", "other.md")
    assert checkpoint(repo, "draft").returncode != 0


def test_task_recovery_requires_committed_plan_and_only_task_draft(repo: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("REVIEW_MODE", "unattended")
    monkeypatch.setenv("REVIEW_START", "tasks-review")
    monkeypatch.setenv("REVIEW_AUTHORIZED", f"example-work:{FEATURE}")
    git(repo, "add", ".specify")
    git(repo, "commit", "-m", "Agreed specification")
    (repo / FEATURE / "tasks.md").write_text("- [ ] T001 First\n", encoding="utf-8")
    assert checkpoint(repo, "draft").returncode != 0
    (repo / FEATURE / "plan.md").write_text("Design\n", encoding="utf-8")
    git(repo, "add", f"{FEATURE}/plan.md")
    git(repo, "commit", "-m", "Reviewed plan")
    assert checkpoint(repo, "draft").returncode == 0
    (repo / "other.md").touch()
    assert checkpoint(repo, "draft").returncode != 0


def test_prerequisite_rejects_different_feature(repo: Path) -> None:
    (repo / ".specify/init-options.json").write_text('{"script":"py"}', encoding="utf-8")
    helper = repo / ".specify/scripts/python/check_prerequisites.py"
    helper.parent.mkdir(parents=True)
    for feature in (FEATURE, "specs/002-other"):
        helper.write_text(
            "import json,sys\n"
            "assert sys.argv[1:] == ['--json','--require-spec','--require-tasks','--include-tasks']\n"
            f"print(json.dumps(dict(FEATURE_DIR='{feature}', AVAILABLE_DOCS=['tasks.md'])))\n",
            encoding="utf-8",
        )
        assert (checkpoint(repo, "prerequisites").returncode == 0) == (feature == FEATURE)


def test_correction_requires_specific_verdict_and_new_unchecked_draft(repo: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    git(repo, "add", ".specify")
    git(repo, "commit", "-m", "Agreed baseline")
    monkeypatch.chdir(repo)
    path = f"{FEATURE}/tasks.md"
    Path(path).write_text("- [ ] T001 Test\n", encoding="utf-8")
    monkeypatch.setenv("REVIEW_SNAPSHOT", runpy.run_path(str(SCRIPT))["_snapshot"]([path]))
    monkeypatch.setenv("REVIEW_RESULT", "review:BLOCKED: needs authorization")
    assert checkpoint(repo, "task-verdict").returncode != 0
    monkeypatch.setenv("REVIEW_RESULT", "review:REVISE: cover omitted scenario")
    assert checkpoint(repo, "task-verdict").stdout == "revise"
    assert checkpoint(repo, "correction").returncode != 0
    Path(path).write_text("- [x] T001 Test scenario\n", encoding="utf-8")
    assert checkpoint(repo, "correction").returncode != 0
    Path(path).write_text("- [ ] T001 Test scenario\n", encoding="utf-8")
    assert checkpoint(repo, "correction").returncode == 0
    assert checkpoint(repo, "task-verdict").returncode != 0


def test_delivery_refuses_gaps_and_uncommitted_corrections(repo: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    tasks = repo / FEATURE / "tasks.md"
    tasks.write_text("- [X] T001 Done\n- [ ] T002 Gap\n", encoding="utf-8")
    git(repo, "add", ".specify", FEATURE)
    git(repo, "commit", "-m", "Partial work")
    monkeypatch.setenv("REVIEW_RESULT", "review:APPROVED")
    assert checkpoint(repo, "delivery").returncode != 0
    tasks.write_text("- [X] T001 Done\n- [x] T002 Fixed\n", encoding="utf-8")
    assert checkpoint(repo, "delivery").returncode != 0
    git(repo, "commit", "-am", "Complete work")
    assert checkpoint(repo, "delivery").returncode == 0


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
