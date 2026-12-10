"""Render PDF pages to PNG files and report font references on request."""

from __future__ import annotations

import argparse
import logging
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

import pymupdf
from console_logging import configure_logging

logger = logging.getLogger(__name__)
MIN_DPI = 36
MAX_DPI = 600


class PreviewError(ValueError):
    """Indicate that a PDF cannot be previewed."""


def _render(pdf: Path, target: Path, dpi: int, *, report_fonts: bool) -> None:
    if target.exists():
        message = "Preview directory already exists; choose a fresh output directory"
        raise PreviewError(message)
    fonts: set[str] = set()
    with pymupdf.open(pdf) as document, TemporaryDirectory(dir=target.parent) as temp:  # type: ignore[no-untyped-call]
        if document.needs_pass or not document:
            message = "Supply an unlocked PDF with at least one page"
            raise PreviewError(message)
        staging = Path(temp) / "pages"
        staging.mkdir()
        for page in document:
            page.get_pixmap(dpi=dpi).save(staging / f"page-{page.number + 1:02d}.png")
            if report_fonts:
                fonts.update(font[3] for font in page.get_fonts())
        staging.rename(target)
    logger.info("Wrote PDF page previews")
    if report_fonts:
        logger.info("Referenced PDF fonts: %r", sorted(fonts))


def main() -> int:
    """Render one or more local PDFs and return the batch exit code."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pdfs", nargs="+", type=Path, help="local PDF files")
    parser.add_argument("-o", "--output-dir", type=Path, default=Path("output/previews"))
    parser.add_argument("--dpi", type=int, default=110)
    parser.add_argument("--fonts", action="store_true", help="report font names from the document")
    args = parser.parse_args()
    if not configure_logging():
        return 2
    if not MIN_DPI <= args.dpi <= MAX_DPI:
        logger.error("DPI must be between 36 and 600")
        return 2
    pdfs: list[Path] = args.pdfs
    if any(not pdf.is_file() or pdf.suffix.lower() != ".pdf" for pdf in pdfs):
        logger.error("Every input must be an existing PDF file")
        return 2
    output_dir: Path = args.output_dir
    targets = [output_dir / pdf.stem for pdf in pdfs]
    if len({target.resolve() for target in targets}) != len(targets):
        logger.error("Inputs would write to the same preview directory")
        return 2
    failed = False
    for pdf, target in zip(pdfs, targets, strict=True):
        try:
            output_dir.mkdir(parents=True, exist_ok=True)
            _render(pdf, target, args.dpi, report_fonts=args.fonts)
        except PreviewError as error:
            logger.error("%s", error)  # noqa: TRY400 - omit tracebacks containing local paths.
            failed = True
        except (OSError, RuntimeError, pymupdf.FileDataError):
            logger.error("Could not read the PDF or write its previews")  # noqa: TRY400 - omit private paths.
            failed = True
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
