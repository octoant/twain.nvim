# make test                 every spec
# make test FILTER=rust     the specs whose path contains "rust"
# make doc                  generate doc/twain.txt from etc/doc-template.txt
# make doc-check            fail when doc/twain.txt is not what make doc gives

NVIM   ?= nvim
FILTER ?=
SOURCES = lua plugin tests

.PHONY: test doc doc-check

test:
	$(NVIM) --headless --clean -u NONE -l tests/run.lua $(FILTER)

doc:
	$(NVIM) --headless --clean -u NONE -l scripts/gen-help.lua

doc-check: doc
	@test -z "$$(git status --porcelain -- doc/twain.txt)" || \
		(git diff -- doc/twain.txt; echo "doc/twain.txt is out of date: run make doc and commit it"; exit 1)
