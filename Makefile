# Compiles the marp deck into pdf and html

# This command only works if you have marp-cli: npm install @marp-team/marp-cli
# Optional: to convert the HTMLs to PDFs using the command line, you will need chrome/chromium
MARP=marp
# Alternatively, you can use marp-cli from docker: run "docker pull marpteam/marp-cli" and use:
MARP=docker run --rm --init -v "$(PWD)":/home/marp/app/ marpteam/marp-cli

IN_DIR=slides
OUT_DIR=build
RELEASE_DIR=release

# You can overwrite these from the command line
# For example: make -e THEME=marp-viu
THEME=marp-viu
THEME_SET=slides-support/slides/themes
THEME_OPTS=--theme $(THEME) --theme-set "$(THEME_SET)"

VERSION=$(shell date '+%Y%m')

all:
	git submodule init
	git submodule update --remote --merge
	make htmls
	make pdfs

prebuild: toc
	mkdir -p $(OUT_DIR)
	cp -r $(IN_DIR)/images $(OUT_DIR)/.

# compile all htmls
htmls: prebuild
	$(MARP) -I $(IN_DIR) -o $(OUT_DIR) --no-config $(THEME_OPTS) --bespoke.progress true --html --bespoke.transition

# make all pdfs
pdfs: prebuild
	PUPPETEER_TIMEOUT=0 $(MARP) -I $(IN_DIR) -o $(OUT_DIR) --no-config $(THEME_OPTS) --pdf --allow-local-files --html --pdf-notes

serve:
	$(MARP) -I $(IN_DIR) $(THEME_OPTS) -w -s --bespoke.progress true --html

# create a release for the general "confidentiality" course
release-crypto1: clean pdfs
	mkdir -p $(RELEASE_DIR)
	rm -f $(RELEASE_DIR)/$(VERSION)-slides.zip
	cd $(OUT_DIR) && rm -f 11-autenticacion.pdf 12-anonimato.pdf 13-bec.pdf A4-firmadigital.pdf A6-casospracticos.pdf
	cd $(OUT_DIR) && zip ../$(RELEASE_DIR)/$(VERSION)-slides.zip *pdf

# create a small release for the crypto2 "authentication" course
release-crypto2: clean pdfs
	mkdir -p $(RELEASE_DIR)
	rm -f $(RELEASE_DIR)/$(VERSION)-slides-crypto2.zip
	cd $(OUT_DIR) && rm -f index.pdf 01-conceptos.pdf 02-historia.pdf 03-simetrics.pdf 04-complejidad.pdf 05-asimetrica.pdf 06-hashes.pdf 08-ransomware.pdf 09-esteganografia.pdf 14-disk.pdf A3-blockchain.pdf A5-rng.pdf
	cd $(OUT_DIR) && mv crypto2/index.pdf index.pdf
	cd $(OUT_DIR) && mv crypto2/02-cifrado.pdf 01-cifrado.pdf
	cd $(OUT_DIR) && mv A4-firmadigital.pdf 02-firmadigital.pdf
	cd $(OUT_DIR) && mv 07-pki.pdf 03a-pki.pdf
	cd $(OUT_DIR) && mv 10-postcuantica.pdf 06a-postcuantica.pdf
	cd $(OUT_DIR) && mv 11-autenticacion.pdf 04-autenticacion.pdf
	cd $(OUT_DIR) && mv 12-anonimato.pdf 05-anonimato.pdf
	cd $(OUT_DIR) && mv 13-bec.pdf 06c-bec.pdf
	cd $(OUT_DIR) && mv A2-protocolos.pdf 03b-protocolos.pdf
	cd $(OUT_DIR) && mv A6-casospracticos.pdf 06b-casospracticos.pdf
	cd $(OUT_DIR) && zip ../$(RELEASE_DIR)/$(VERSION)-slides-crypto2.zip *pdf

# fix the TOC for all files
toc:
	find $(IN_DIR) -name '*.md' -exec python3 slides-support/maketoc.py --input \{} --level 2 \;

clean:
	/bin/rm -rf $(OUT_DIR)

.PHONY: all clean
