# Markdown to PDF

Convert Markdown to PDF with markdown-it-py and WeasyPrint. Install pinned
compatible dependencies using the project's environment. For native libraries
and platform-specific installation, see the
[WeasyPrint installation guide](https://doc.courtbouillon.org/weasyprint/stable/first_steps.html).

```bash
python "$SKILL_DIR/scripts/md_to_pdf.py" "$SKILL_DIR/assets/example.md" --html
```

Set `SKILL_DIR` to the installed `document-conversion` directory. Inputs can be
Markdown files or directories expanded to their immediate `*.md` files.
Outputs default to `output/<stem>.pdf`; `--output-dir` changes the directory
and `--html` also saves intermediate HTML. Debug HTML should not be opened in
a browser for untrusted input. Existing outputs require `--overwrite`.

The [default stylesheet](../assets/print.css) uses A4 and neutral print styles.
Add `--css` one or more times to layer styles, or use `--no-default-css` with
your own stylesheet. `--lang` sets the document language (default `und`).
Tables and strikethrough are enabled. Leading mapping-style front matter is
hidden; the first visible H1 or, failing that, H2 supplies the document title.

| Standalone comment | Effect |
| --- | --- |
| `<!-- pagebreak -->` | Start a new page |
| `<!-- keep -->` and `<!-- /keep -->` | Keep enclosed blocks together when they fit |
| `<!-- lines: N -->` | Add 1 to 30 writing lines |

Indent a directive under a list item to keep it inside that item. Directives
inside fenced code examples are left as text.

Source HTML is escaped by default; `--allow-html` enables it for trusted input.
External resource fetches are blocked even then. File resources must resolve
inside the input directory or a supplied or bundled stylesheet directory.
Choose those inputs from a trusted location; the fetch policy is not a
sandbox for hostile documents. It does not remove PDF hyperlinks.

Use the [preview procedure](pdf-preview.md) to check page size, clipping,
separation of sections, fonts and non-ASCII characters. Exit codes: `0` success,
`1` a document failed, `2` invalid arguments, configuration or colliding paths.
