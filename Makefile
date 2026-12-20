# Tools run in pinned Docker images: no local install, same versions in CI.
RUMDL_IMAGE  := ghcr.io/rvben/rumdl:0.4.2
LYCHEE_IMAGE := lycheeverse/lychee:0.24.2
DOCKER_RUN   := docker run --rm --user $$(id -u):$$(id -g) --volume "$(CURDIR)":/work --workdir /work

.PHONY: hooks lint lint-markdown lint-links

## Enable the versioned git hooks in .githooks/ (once per clone).
hooks:
	git config core.hooksPath .githooks

## Lint everything (fast enough for a pre-commit hook).
lint: lint-markdown lint-links

## Markdown structure and style (rumdl).
lint-markdown:
	$(DOCKER_RUN) $(RUMDL_IMAGE) check .

## Links between local files, including #anchors (lychee, offline: no network).
lint-links:
	$(DOCKER_RUN) $(LYCHEE_IMAGE) --offline --include-fragments --no-progress '**/*.md'
