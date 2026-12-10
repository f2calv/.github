# PDF Preview

Render local PDF pages to PNG with PyMuPDF. Set `SKILL_DIR` to the installed
`document-conversion` directory.

```bash
python "$SKILL_DIR/scripts/render_pages.py" output/example.pdf --fonts
```

Pass one or more PDFs. Images are written to `output/previews/<stem>/page-NN.png`
by default. Use `--output-dir` for another destination. Existing preview
directories are not replaced; use a fresh destination for another pass.
Use `--dpi` between 36 and 600 (default 110). `--fonts` reports the font names
referenced by the PDF; it does not certify that their programs are embedded.

Inspect the pages for clipping, fallback glyphs, awkward breaks and material
that should be on a separate page. Report any pages or checks not reviewed.

Exit codes: `0` success, `1` at least one preview failed, `2` invalid arguments,
configuration or colliding paths.
