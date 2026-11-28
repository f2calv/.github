"""Translate print directives and Markdown into standalone HTML."""

from __future__ import annotations

import re
from html import escape
from typing import TYPE_CHECKING

from markdown_it import MarkdownIt

if TYPE_CHECKING:
    from collections.abc import Iterator

MAX_LINES = 30
_MIN_FRONT_MATTER_LINES = 2
_MAPPING_KEY = re.compile(r"^[A-Za-z_][A-Za-z0-9_-]*:\s")
_DIRECTIVE = re.compile(
    r"^(?P<indent>[ \t]*)<!--\s*(?P<name>pagebreak|lines|keep|/keep)\s*(?::\s*(?P<value>\S+)\s*)?-->[ \t]*$",
    re.IGNORECASE,
)
_FENCE = re.compile(r"^[ \t]*(?P<marker>`{3,}|~{3,})(?P<rest>.*)$")


class LayoutError(ValueError):
    """Indicate malformed front matter or an invalid layout directive."""


def _strip_front_matter(markdown: str) -> str:
    lines = markdown.splitlines(keepends=True)
    if len(lines) < _MIN_FRONT_MATTER_LINES or lines[0].strip() != "---" or not _MAPPING_KEY.match(lines[1]):
        return markdown
    for index, line in enumerate(lines[2:], start=2):
        if line.strip() == "---":
            return "\n" * (index + 1) + "".join(lines[index + 1 :])
    message = "YAML front matter is missing its closing delimiter"
    raise LayoutError(message)


def _lines_html(value: str | None, line_number: int) -> str:
    if value is not None and value.isascii() and value.isdecimal() and len(value) <= len(str(MAX_LINES)):
        count = int(value)
        if 1 <= count <= MAX_LINES:
            return '<div class="lines">' + '<div class="line"></div>' * count + "</div>"
    message = f"Line {line_number}: 'lines' needs a count between 1 and {MAX_LINES}"
    raise LayoutError(message)


def _unfenced_lines(markdown: str) -> Iterator[tuple[str, bool]]:
    fence: str | None = None
    for line in markdown.splitlines():
        if match := _FENCE.match(line):
            marker = match["marker"]
            if fence is None:
                fence = marker
            elif marker.startswith(fence) and not match["rest"].strip():
                fence = None
        yield line, fence is None


def _expand_directives(markdown: str) -> tuple[str, dict[int, str]]:
    output: list[str] = []
    generated: dict[int, str] = {}
    open_keeps = 0
    for line_number, (line, unfenced) in enumerate(_unfenced_lines(markdown), start=1):
        directive = _DIRECTIVE.match(line) if unfenced else None
        if directive is None:
            output.append(line)
            continue
        name = directive["name"].lower()
        if name != "lines" and directive["value"] is not None:
            message = f"Line {line_number}: this directive takes no value"
            raise LayoutError(message)
        match name:
            case "pagebreak":
                block = '<div class="page-break"></div>'
            case "keep":
                open_keeps += 1
                block = '<div class="keep">'
            case "/keep":
                open_keeps -= 1
                if open_keeps < 0:
                    message = f"Line {line_number}: '/keep' has no matching 'keep'"
                    raise LayoutError(message)
                block = "</div>"
            case _:
                block = _lines_html(directive["value"], line_number)
        generated[len(output) + 1] = block
        output.extend(("", directive["indent"] + block, ""))
    if open_keeps:
        message = f"{open_keeps} 'keep' directive(s) are not closed"
        raise LayoutError(message)
    return "\n".join(output) + "\n", generated


def markdown_to_html(markdown: str, *, lang: str, fallback_title: str, allow_html: bool) -> str:
    """Render Markdown, escaping source HTML unless the caller trusts it."""
    parser = MarkdownIt("commonmark", {"html": True}).enable(["table", "strikethrough"])
    expanded, generated = _expand_directives(_strip_front_matter(markdown))
    tokens = parser.parse(expanded, {})
    if not allow_html:
        for token in tokens:
            if token.type == "html_block" and (not token.map or generated.get(token.map[0]) != token.content.strip()):
                token.type = "text"
            for child in token.children or ():
                if child.type == "html_inline":
                    child.type = "text"
    title = next(
        (
            tokens[index + 1].content.strip()
            for tag in ("h1", "h2")
            for index, token in enumerate(tokens[:-1])
            if token.type == "heading_open" and token.tag == tag and tokens[index + 1].content.strip()
        ),
        fallback_title,
    )
    body = parser.renderer.render(tokens, parser.options, {})
    return (
        f'<!doctype html>\n<html lang="{escape(lang)}">\n<head><meta charset="utf-8">'
        f"<title>{escape(title)}</title></head>\n<body>\n{body}</body>\n</html>\n"
    )
