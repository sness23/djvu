# djvu

Tools and notes for using **DjVu** as an alternative to PDF for archived
scans, with OCR text layers and optional math/LaTeX extraction, plus an
inline web viewer for [doi.bio](https://doi.bio).

## Why DjVu

For scanned bitonal/grayscale pages, DjVu is typically **10–20% the size**
of an equivalent PDF, with a smarter layered model (JB2 shared-symbol
compression for text, IW44 wavelet for backgrounds). It supports a hidden
text layer like PDF, so files stay searchable. The format has stagnated
since ~2020 but the file format itself, `djvulibre`, and the JS viewer are
all stable.

## Pipeline

```
input.pdf ─► ocrmypdf (Tesseract text layer)
             │
             ├─► pdf2djvu ─► OUT/base.djvu
             └─► copy     ─► OUT/base.pdf      (sidecar, for non-DjVu viewers)

input.djvu ─► copy       ─► OUT/base.djvu
              └─► ddjvu  ─► OUT/base.pdf      (sidecar)

(optional tier 2)
*.{pdf,djvu} ─► Pix2Text ─► OUT/base.md       (text + math + tables)
```

## Install

```bash
make deps          # apt: djvulibre-bin pdf2djvu ocrmypdf tesseract-ocr
make deps-math     # pip: pix2text (optional, heavy — PyTorch)
```

## Use

```bash
# Single PDF/DjVu -> vault
make ingest FILE=~/Downloads/turing-1936.pdf

# Math/structured extraction
make ocr-math FILE=~/Downloads/lecture5.pdf

# DjVu -> PDF only
make djvu2pdf FILE=foo.djvu
```

Output defaults to `~/data/dev/www/vaults/sness/djvu/` (override with
`OUT_DIR=`).

## doi.bio viewer integration

`public/js/djvu-viewer/{djvu.js,djvu_viewer.js}` is the
[RussCoder/djvujs](https://github.com/RussCoder/djvujs) prebuilt bundle.

The doi.bio `converter.js` recognises Obsidian-style embeds:

```markdown
![[paper.djvu]]
```

and renders an embedded viewer. Plain `[[paper.djvu]]` becomes a link to
the file, which the viewer extension also handles.

## OCR depth — why these tools

| Need | Tool | Notes |
|---|---|---|
| Searchable text layer | `ocrmypdf` (Tesseract) | Default. Fast, no GPU. |
| Math equations + tables | `pix2text` | Free local Mathpix replacement. PyTorch. |
| Single-equation grab | `pix2tex` (`latexocr` GUI) | Clipboard-driven, not in pipeline. |

`ocrodjvu` is intentionally **not** used — it was Python 2 and dropped from
Ubuntu 24.04. `ocrmypdf` + `pdf2djvu` is the modern replacement and gives
better OCR quality.

## Files

- `Makefile` — `deps`, `ingest`, `ocr-math`, `djvu2pdf`
- `scripts/ingest.sh` — PDF/DjVu → DjVu + PDF sidecar, with OCR text layer
- `scripts/ocr-math.sh` — Tier-2: Pix2Text → Markdown sidecar
