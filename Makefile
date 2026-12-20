# Build the portable reader and its machine-readable reference graph together.
.PHONY: dist
dist:
	sigil dist
	cp sigil/index.toml sigil/dist/index.toml
