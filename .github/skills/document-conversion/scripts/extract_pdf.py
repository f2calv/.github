"""Extract embedded PDF text to a Markdown draft without inferring structure."""

from __future__ import annotations

import argparse
import logging
import re
import sys
from pathlib import Path

import pymupdf
from console_logging import configure_logging

logger = logging.getLogger(__name__)


class ExtractionError(ValueError):
    """Indicate that the PDF cannot be extracted as a complete text draft."""


def _escape_markdown(text: str) -> str:
    text = text.replace("&", "&amp;")
    text = re.sub(r"([\\`*_{}\[\]<>#|])", r"\\\1", text)
    text = re.sub(r"^(\s*)([-+=!])", r"\1\\\2", text, flags=re.MULTILINE)
    return re.sub(r"^(\s*\d+)([.)])(?=\s)", r"\1\\\2", text, flags=re.MULTILINE)


def _extract(pdf: Path) -> str:
    paragraphs: list[str] = []
    textless: list[int] = []
    with pymupdf.open(pdf) as document:  # type: ignore[no-untyped-call]
        if document.needs_pass:
            message = "Password-protected PDF; supply an unlocked copy"
            raise ExtractionError(message)
        if not document:
            message = "PDF contains no pages"
            raise ExtractionError(message)
        for page in document:
            blocks = page.get_text("blocks", sort=True)
            parts = [
                _escape_markdown("\n".join(line.strip() for line in text.splitlines()))
                for block in blocks
                if block[6] == 0 and (text := block[4].strip())
            ]
            if not parts:
                textless.append(page.number + 1)
            paragraphs.extend(parts)
    if textless:
        pages = ", ".join(map(str, textless))
        message = f"No embedded text on PDF pages {pages}; inspect for blank pages or local OCR"
        raise ExtractionError(message)
    return "\n\n".join(paragraphs) + "\n"


def _write_draft(pdf: Path, target: Path, *, overwrite: bool) -> None:
    if not overwrite and target.exists():
        message = "Output already exists; use --overwrite to replace it"
        raise ExtractionError(message)
    draft = _extract(pdf)
    target.parent.mkdir(parents=True, exist_ok=True)
    with target.open("w" if overwrite else "x", encoding="utf-8", newline="\n") as output:
        output.write(draft)


def main() -> int:
    """Extract one or more local PDFs and return the batch exit code."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pdfs", nargs="+", type=Path, help="local PDF files")
    parser.add_argument("-o", "--output-dir", type=Path, help="write drafts here instead of beside each PDF")
    parser.add_argument("--overwrite", action="store_true", help="replace existing Markdown files")
    args = parser.parse_args()
    if not configure_logging():
        return 2
    pdfs: list[Path] = args.pdfs
    if any(not pdf.is_file() or pdf.suffix.lower() != ".pdf" for pdf in pdfs):
        logger.error("Every input must be an existing PDF file")
        return 2
    targets = [(args.output_dir or pdf.parent) / f"{pdf.stem}.md" for pdf in pdfs]
    if len({target.resolve() for target in targets}) != len(targets):
        logger.error("Inputs would write to the same Markdown file")
        return 2
    if {target.resolve() for target in targets} & {pdf.resolve() for pdf in pdfs}:
        logger.error("A Markdown output would replace a PDF input")
        return 2
    failed = False
    for pdf, target in zip(pdfs, targets, strict=True):
        try:
            _write_draft(pdf, target, overwrite=args.overwrite)
        except ExtractionError as error:
            logger.error("%s", error)  # noqa: TRY400 - omit tracebacks containing local paths.
            failed = True
        except (OSError, RuntimeError, pymupdf.FileDataError):
            logger.error("Could not read the PDF or write the Markdown draft")  # noqa: TRY400 - omit private paths.
            failed = True
        else:
            logger.info("Wrote Markdown draft")
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
