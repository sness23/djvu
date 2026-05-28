.PHONY: deps deps-math ingest ocr-math djvu2pdf clean help

# Defaults overridable on the command line, e.g. `make ingest FILE=foo.pdf`
FILE      ?=
OUT_DIR   ?= $(HOME)/data/dev/www/vaults/sness/djvu
OCR_LANG  ?= eng
DPI       ?= 300
PIX2TEXT  ?= pix2text

help:
	@echo "Targets:"
	@echo "  deps        Install system tools (djvulibre-bin pdf2djvu ocrmypdf tesseract-ocr)"
	@echo "  deps-math   Install pix2text (heavy: PyTorch). Optional."
	@echo "  ingest      FILE=foo.pdf|foo.djvu  -> OCR + DjVu + sidecar PDF, written to OUT_DIR"
	@echo "  ocr-math    FILE=foo.djvu|foo.pdf  -> sidecar .md with text+math (Pix2Text)"
	@echo "  djvu2pdf    FILE=foo.djvu          -> foo.pdf (preserves OCR text layer)"
	@echo ""
	@echo "Vars: OUT_DIR=$(OUT_DIR)  OCR_LANG=$(OCR_LANG)  DPI=$(DPI)"

deps:
	sudo apt update
	sudo apt install -y djvulibre-bin pdf2djvu ocrmypdf tesseract-ocr tesseract-ocr-$(OCR_LANG)

deps-math:
	pip install --user pix2text

ingest:
	@test -n "$(FILE)" || (echo "Usage: make ingest FILE=path/to/foo.pdf" >&2; exit 1)
	mkdir -p $(OUT_DIR)
	scripts/ingest.sh "$(FILE)" "$(OUT_DIR)" "$(OCR_LANG)" "$(DPI)"

ocr-math:
	@test -n "$(FILE)" || (echo "Usage: make ocr-math FILE=path/to/foo.djvu" >&2; exit 1)
	scripts/ocr-math.sh "$(FILE)" "$(OUT_DIR)" "$(PIX2TEXT)"

djvu2pdf:
	@test -n "$(FILE)" || (echo "Usage: make djvu2pdf FILE=path/to/foo.djvu" >&2; exit 1)
	ddjvu -format=pdf -quality=85 "$(FILE)" "$${FILE%.djvu}.pdf"
