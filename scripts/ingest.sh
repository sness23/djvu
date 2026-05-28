#!/usr/bin/env bash
# Ingest one PDF or DjVu file into the vault:
#   1. If PDF: ocrmypdf adds a Tesseract text layer (skips if already OCR'd).
#   2. pdf2djvu produces a DjVu with the text layer preserved.
#   3. ddjvu produces a PDF sidecar (so browsers without djvu.js can still read it).
#   4. Outputs: $OUT/<base>.djvu + $OUT/<base>.pdf
#
# Usage: ingest.sh <input> <out_dir> <lang> <dpi>

set -euo pipefail

IN="${1:?usage: ingest.sh <input> <out_dir> <lang> <dpi>}"
OUT="${2:?missing out_dir}"
LANG="${3:-eng}"
DPI="${4:-300}"

[[ -f "$IN" ]] || { echo "no such file: $IN" >&2; exit 1; }
mkdir -p "$OUT"

base="$(basename "${IN%.*}")"
ext="${IN##*.}"
ext="${ext,,}"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

case "$ext" in
  pdf)
    echo "[1/3] OCR (ocrmypdf, lang=$LANG)"
    ocrmypdf --skip-text --optimize 1 --language "$LANG" --output-type pdf "$IN" "$work/ocr.pdf"

    echo "[2/3] PDF -> DjVu (pdf2djvu, dpi=$DPI)"
    pdf2djvu --dpi="$DPI" --quiet -o "$OUT/$base.djvu" "$work/ocr.pdf"

    echo "[3/3] PDF sidecar"
    cp "$work/ocr.pdf" "$OUT/$base.pdf"
    ;;

  djvu|djv)
    echo "[1/2] DjVu in place"
    cp "$IN" "$OUT/$base.djvu"

    # If the DjVu already has a text layer, ddjvu copies it through.
    echo "[2/2] DjVu -> PDF sidecar"
    ddjvu -format=pdf -quality=85 "$OUT/$base.djvu" "$OUT/$base.pdf"
    ;;

  *)
    echo "unsupported extension: $ext (want pdf|djvu)" >&2
    exit 2
    ;;
esac

echo ""
echo "ok:"
echo "  $OUT/$base.djvu"
echo "  $OUT/$base.pdf"
echo ""

# doi.bio wiki-links resolve from the vault root, so [[foo]] -> /foo.
# If OUT lives under .../vaults/<subdomain>/<subpath>/, derive <subpath>/<base>.
embed_path="$base"
abs_out="$(cd "$OUT" && pwd)"
if [[ "$abs_out" =~ /vaults/[^/]+/(.+)$ ]]; then
    embed_path="${BASH_REMATCH[1]}/$base"
fi

echo "Embed in markdown (place the .md at the vault root):"
echo "  ![[${embed_path}.djvu]]"
