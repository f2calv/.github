# PDF to Markdown

Extract embedded text with PyMuPDF and review the resulting Markdown draft.
Set `SKILL_DIR` to the installed `document-conversion` directory.

```bash
python "$SKILL_DIR/scripts/extract_pdf.py" source.pdf --output-dir output/drafts
```

Pass one or more local PDFs. By default each draft is written alongside its
source as `<stem>.md`. Use `--output-dir` for private or unreviewed output.
Existing drafts are protected unless `--overwrite` is supplied. Conflicting
output paths are rejected before any conversion starts.

The extractor escapes Markdown syntax. It does not infer headings, tables,
emphasis, headers or footers, or perform OCR. A page without embedded text
fails the entire document without writing a draft. Inspect the affected pages
for an intentional blank or a scan; OCR is a separate, local workflow.

Compare the draft to [page previews](pdf-preview.md). Check reading order,
columns, tables, symbols and gaps. Restore structure supported by the source
and mark uncertain text rather than guessing. Keep editorial corrections
separate and follow the project's page-reference requirements.

Exit codes: `0` success, `1` at least one extraction failed, `2` invalid
arguments, configuration or colliding paths.
