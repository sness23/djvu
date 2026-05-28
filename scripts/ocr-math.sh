#!/usr/bin/env bash
# Tier-2 OCR: extract text + math + tables to Markdown using Pix2Text.
# Requires `pip install pix2text` (heavy: PyTorch). Optional.
#
# Usage: ocr-math.sh <input.djvu|input.pdf> <out_dir> [pix2text_cmd]

set -euo pipefail

IN="${1:?usage: ocr-math.sh <input> <out_dir> [pix2text_cmd]}"
OUT="${2:?missing out_dir}"
P2T="${3:-pix2text}"

[[ -f "$IN" ]] || { echo "no such file: $IN" >&2; exit 1; }
command -v "$P2T" >/dev/null 2>&1 || { echo "missing $P2T (try: make deps-math)" >&2; exit 1; }
mkdir -p "$OUT"

base="$(basename "${IN%.*}")"
ext="${IN##*.}"
ext="${ext,,}"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Pix2Text takes a PDF or image, not DjVu — render DjVu pages to a temp PDF first.
case "$ext" in
  djvu|djv)
    echo "[1/2] DjVu -> PDF (for pix2text)"
    ddjvu -format=pdf -quality=85 "$IN" "$work/in.pdf"
    src="$work/in.pdf"
    ;;
  pdf)
    src="$IN"
    ;;
  *)
    echo "unsupported extension: $ext" >&2
    exit 2
    ;;
esac

echo "[2/2] Pix2Text (text + math + tables -> Markdown)"
"$P2T" predict-pdf -p "$src" --output-dir "$work/p2t" --resized-shape 768

# Pix2Text emits per-page .md; concatenate into one sidecar.
{
  echo "# $base"
  echo ""
  for f in "$work/p2t"/*.md; do
    [[ -f "$f" ]] || continue
    cat "$f"
    echo ""
    echo "---"
    echo ""
  done
} > "$OUT/$base.md"

echo ""
echo "ok: $OUT/$base.md"
