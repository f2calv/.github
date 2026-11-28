"""Verify the document-conversion command-line contracts with synthetic files."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path
from typing import TYPE_CHECKING

import pymupdf
import pytest

if TYPE_CHECKING:
    from collections.abc import Sequence

SKILL = Path(__file__).resolve().parents[2]


def _run(workspace: Path, script: str, *args: Path | str) -> subprocess.CompletedProcess[str]:
    command = [sys.executable, str(SKILL / "scripts" / script), *map(str, args)]
    return subprocess.run(command, cwd=workspace, capture_output=True, text=True, timeout=30, check=False)  # noqa: S603 - fixed CLI fixtures.


def _pdf(path: Path, pages: Sequence[str]) -> None:
    with pymupdf.open() as document:  # type: ignore[no-untyped-call]
        for text in pages:
            page = document.new_page()
            page.insert_text((72, 72), text)
        document.save(path)


def test_renders_a4_and_previews_each_page_from_another_directory(tmp_path: Path) -> None:
    render = _run(tmp_path, "md_to_pdf.py", SKILL / "assets/example.md", "--html")
    preview = _run(tmp_path, "render_pages.py", "output/example.pdf", "--fonts")

    assert render.returncode == preview.returncode == 0, render.stderr + preview.stderr
    assert not render.stdout
    assert not preview.stdout
    assert str(SKILL) not in render.stderr
    assert "Referenced PDF fonts" in preview.stderr
    with pymupdf.open(tmp_path / "output/example.pdf") as document:  # type: ignore[no-untyped-call]
        assert len(document) == 2
        assert document[0].rect.width == pytest.approx(595.28, abs=0.1)
        assert document[0].rect.height == pytest.approx(841.89, abs=0.1)
        assert "Appendix" not in document[0].get_text()
        assert "Äpfel, Füße, café" in document[1].get_text()
    assert sorted(p.name for p in (tmp_path / "output/previews/example").iterdir()) == ["page-01.png", "page-02.png"]


def test_preserves_directive_placement_and_escapes_source_html(tmp_path: Path) -> None:
    source = tmp_path / "source.md"
    source.write_text(
        "---\ntitle: Internal\n---\n\n# Visible\n\n1. Item\n\n   <!-- lines: 2 -->\n\n"
        '<div class="page-break"></div>\n\n```text\n<!-- pagebreak -->\n```\n',
        encoding="utf-8",
    )

    result = _run(tmp_path, "md_to_pdf.py", source, "--html")

    assert result.returncode == 0, result.stderr
    html = (tmp_path / "output/source.html").read_text(encoding="utf-8")
    assert "<title>Visible</title>" in html
    assert "Internal" not in html
    assert html.index("<li>") < html.index('class="lines"') < html.index("</li>")
    assert html.count('class="line"') == 2
    assert '<div class="page-break"></div>' not in html
    assert "&lt;!-- pagebreak --&gt;" in html


@pytest.mark.parametrize("kind", ["remote", "outside", "symlink", "css-import"])
def test_rejects_resource_fetches_outside_allowed_roots(tmp_path: Path, kind: str) -> None:
    outside = tmp_path / "other.svg"
    outside.write_text('<svg xmlns="http://www.w3.org/2000/svg" width="1" height="1"/>', encoding="utf-8")
    root = tmp_path / "documents"
    root.mkdir()
    source = root / "source.md"
    extra: list[Path | str] = []
    match kind:
        case "remote":
            content = "![image](https://example.invalid/image.svg)"
        case "outside":
            content = f'<img src="{outside.as_uri()}" alt="image">'
            extra = ["--allow-html"]
        case "symlink":
            (root / "link.svg").symlink_to(outside)
            content = "![image](link.svg)"
        case _:
            css = root / "style.css"
            css.write_text('@import "https://example.invalid/style.css";', encoding="utf-8")
            extra = ["--css", css]
            content = "# Title"
    source.write_text(content, encoding="utf-8")

    result = _run(tmp_path, "md_to_pdf.py", source, *extra)

    assert result.returncode == 1
    assert "permitted local directories" in result.stderr
    assert str(tmp_path) not in result.stderr
    assert "example.invalid" not in result.stderr
    assert not (tmp_path / "output/source.pdf").exists()


def test_allows_relative_document_assets(tmp_path: Path) -> None:
    (tmp_path / "icon.svg").write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20"><rect width="20" height="20"/></svg>', encoding="utf-8"
    )
    (tmp_path / "source.md").write_text("![Square](icon.svg)\n", encoding="utf-8")

    result = _run(tmp_path, "md_to_pdf.py", "source.md")

    assert result.returncode == 0, result.stderr
    with pymupdf.open(tmp_path / "output/source.pdf") as document:  # type: ignore[no-untyped-call]
        assert document[0].get_drawings()


def test_extracts_literal_text_and_protects_the_reviewed_draft(tmp_path: Path) -> None:
    _pdf(tmp_path / "source.pdf", ["# Bäume, Füße", "*literal* &copy;"])

    initial = _run(tmp_path, "extract_pdf.py", "source.pdf")
    target = tmp_path / "source.md"
    draft = target.read_text(encoding="utf-8")
    target.write_text("Reviewed", encoding="utf-8")
    refused = _run(tmp_path, "extract_pdf.py", "source.pdf")

    assert initial.returncode == 0, initial.stderr
    assert draft == "\\# Bäume, Füße\n\n\\*literal\\* &amp;copy;\n"
    assert refused.returncode == 1
    assert "Output already exists" in refused.stderr
    assert target.read_text(encoding="utf-8") == "Reviewed"
    assert _run(tmp_path, "extract_pdf.py", "source.pdf", "--overwrite").returncode == 0
    assert target.read_text(encoding="utf-8") == draft


def test_extraction_does_not_write_a_partial_draft(tmp_path: Path) -> None:
    _pdf(tmp_path / "source.pdf", ["Extractable text", ""])

    result = _run(tmp_path, "extract_pdf.py", "source.pdf")

    assert result.returncode == 1
    assert "No embedded text on PDF pages 2" in result.stderr
    assert not (tmp_path / "source.md").exists()


@pytest.mark.parametrize(("script", "suffix"), [("extract_pdf.py", ".pdf"), ("render_pages.py", ".pdf"), ("md_to_pdf.py", ".md")])
def test_rejects_batch_collisions_before_writing(tmp_path: Path, script: str, suffix: str) -> None:
    sources = []
    for folder in ("first", "second"):
        source = tmp_path / folder / f"source{suffix}"
        source.parent.mkdir()
        source.touch()
        sources.append(source)

    result = _run(tmp_path, script, *sources, "--output-dir", "result")

    assert result.returncode == 2
    assert not (tmp_path / "result").exists()
