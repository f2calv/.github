"""Convert Markdown to PDF with a local-only resource policy."""

from __future__ import annotations

import argparse
import logging
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import TYPE_CHECKING
from urllib.parse import urlsplit
from urllib.request import url2pathname

from console_logging import configure_logging
from markdown_layout import LayoutError, markdown_to_html
from weasyprint import CSS, HTML  # type: ignore[import-untyped]
from weasyprint.text.fonts import FontConfiguration  # type: ignore[import-untyped]
from weasyprint.urls import FatalURLFetchingError, URLFetcher  # type: ignore[import-untyped]

if TYPE_CHECKING:
    from weasyprint.urls import URLFetcherResponse

logger = logging.getLogger(__name__)
DEFAULT_STYLESHEET = Path(__file__).resolve().parents[1] / "assets" / "print.css"


class _LocalFetcher(URLFetcher):  # type: ignore[misc]  # WeasyPrint does not provide typed interfaces.
    def __init__(self, roots: tuple[Path, ...]) -> None:
        super().__init__(allowed_protocols=("file",), allow_redirects=False)
        self._roots = roots
        self.failed = False

    def fetch(self, url: str, headers: dict[str, str] | None = None) -> URLFetcherResponse:
        """Read only local files whose resolved path stays in a permitted directory."""
        try:
            parts = urlsplit(url)
            if parts.scheme == "file" and not parts.netloc:
                path = Path(url2pathname(parts.path)).resolve()
                if any(path.is_relative_to(root) for root in self._roots):
                    return super().fetch(path.as_uri(), headers)
        except (OSError, RuntimeError, ValueError):
            self.failed = True
            message = "Could not read a permitted local resource"
            raise FatalURLFetchingError(message) from None
        self.failed = True
        message = "Blocked a resource outside the permitted local directories"
        raise FatalURLFetchingError(message)


@dataclass(frozen=True, slots=True)
class _Options:
    stylesheets: tuple[Path, ...]
    lang: str
    allow_html: bool
    write_html: bool
    overwrite: bool


def _convert(source: Path, target: Path, options: _Options) -> None:
    mode = "wb" if options.overwrite else "xb"
    debug = target.with_suffix(".html")
    if not options.overwrite and (target.exists() or (options.write_html and debug.exists())):
        message = "Output already exists; use --overwrite to replace it"
        raise LayoutError(message)
    markdown = source.read_text(encoding="utf-8")  # nosec S8707 - caller-selected local CLI file; no HTTP or LLM input.
    document = markdown_to_html(markdown, lang=options.lang, fallback_title=source.stem, allow_html=options.allow_html)
    source_dir = source.resolve().parent
    fetcher = _LocalFetcher((source_dir, *(path.resolve().parent for path in options.stylesheets)))
    fonts = FontConfiguration()
    stylesheets = [CSS(filename=str(path), url_fetcher=fetcher, font_config=fonts) for path in options.stylesheets]
    pdf = HTML(string=document, base_url=source_dir.as_uri() + "/", url_fetcher=fetcher).write_pdf(
        stylesheets=stylesheets, font_config=fonts
    )
    if fetcher.failed:
        message = "A document resource was blocked or unreadable"
        raise LayoutError(message)
    target.parent.mkdir(parents=True, exist_ok=True)
    with target.open(mode) as output:
        output.write(pdf)
    if options.write_html:
        with debug.open("w" if options.overwrite else "x", encoding="utf-8", newline="\n") as output:
            output.write(document)


def _parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("inputs", nargs="+", type=Path, help="Markdown files or directories of *.md files")
    parser.add_argument("-o", "--output-dir", type=Path, default=Path("output"))
    parser.add_argument("--css", action="append", type=Path, default=[], help="append a stylesheet; repeatable")
    parser.add_argument("--no-default-css", action="store_true", help="use only the caller's stylesheets")
    parser.add_argument("--lang", default="und", help="HTML language tag (default: undetermined)")
    parser.add_argument("--html", action="store_true", help="also save intermediate HTML")
    parser.add_argument("--allow-html", action="store_true", help="enable raw HTML for trusted inputs")
    parser.add_argument("--overwrite", action="store_true", help="replace existing outputs")
    return parser.parse_args()


def main() -> int:
    """Convert Markdown inputs and return the batch exit code."""
    args = _parse_args()
    if not configure_logging():
        return 2
    # Third-party messages can include untrusted URLs, markup and local paths.
    logging.getLogger("weasyprint").disabled = True
    logging.getLogger("weasyprint.progress").disabled = True
    stylesheets = (*(() if args.no_default_css else (DEFAULT_STYLESHEET,)), *args.css)
    inputs: list[Path] = args.inputs
    if any(not path.is_file() for path in stylesheets) or any(
        not path.is_dir() and (not path.is_file() or path.suffix.lower() != ".md") for path in inputs
    ):
        logger.error("Supply existing Markdown inputs and stylesheet files")
        return 2
    sources = [file for path in inputs for file in (sorted(path.glob("*.md")) if path.is_dir() else [path]) if file.is_file()]
    if not sources:
        logger.error("No Markdown files found")
        return 2
    output_dir: Path = args.output_dir
    targets = [output_dir / f"{source.stem}.pdf" for source in sources]
    outputs = [*targets, *(target.with_suffix(".html") for target in targets if args.html)]
    resolved = {output.resolve() for output in outputs}
    if len(resolved) != len(outputs) or resolved.intersection(path.resolve() for path in (*sources, *stylesheets)):
        logger.error("Output paths collide with each other or with inputs")
        return 2
    options = _Options(stylesheets, args.lang, args.allow_html, args.html, args.overwrite)
    failed = False
    for source, target in zip(sources, targets, strict=True):
        try:
            _convert(source, target, options)
        except (LayoutError, FatalURLFetchingError) as error:
            logger.error("%s", error)  # noqa: TRY400 - omit tracebacks containing local paths.
            failed = True
        except (OSError, UnicodeError, ValueError, RuntimeError):
            logger.error("Could not read Markdown, render the document or write its outputs")  # noqa: TRY400 - omit private paths.
            failed = True
        else:
            logger.info("Wrote PDF")
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
