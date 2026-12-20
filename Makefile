# Tools run in pinned Docker images: no local install, same versions in CI.
RUMDL_IMAGE  := ghcr.io/rvben/rumdl:0.4.2
LYCHEE_IMAGE := lycheeverse/lychee:0.24.2
ZIZMOR_IMAGE := ghcr.io/zizmorcore/zizmor:1.33.1
DOCKER_RUN   := docker run --rm --user $$(id -u):$$(id -g) --volume "$(CURDIR)":/work --workdir /work
# PHP tools are Composer dev dependencies: they run in the development image.
# GITHUB_TOKEN, when set (CI), lets Mago download its binary without rate limits.
PHP_RUN      := docker compose run --rm --no-deps -T --env GITHUB_TOKEN php

.PHONY: hooks lint lint-markdown lint-links lint-workflows lint-php fix

## Enable the versioned git hooks in .githooks/ (once per clone).
hooks:
	git config core.hooksPath .githooks

## Lint everything (fast enough for a pre-commit hook).
lint: lint-markdown lint-links lint-workflows lint-php

## Markdown structure and style (rumdl).
lint-markdown:
	$(DOCKER_RUN) $(RUMDL_IMAGE) check .

## Links between local files, including #anchors (lychee, offline: no network).
## Only Markdown files git tracks or could track: vendor/ and var/ are skipped.
lint-links:
	$(DOCKER_RUN) $(LYCHEE_IMAGE) --offline --include-fragments --no-progress \
		$$(git ls-files --cached --others --exclude-standard '*.md')

## GitHub Actions security audit (zizmor, offline: no GitHub token needed).
lint-workflows:
	$(DOCKER_RUN) $(ZIZMOR_IMAGE) --offline .github/

## PHP: formatting, lint and static analysis (Mago, then PHPStan at level max).
lint-php:
	$(PHP_RUN) sh -c 'vendor/bin/mago fmt --check \
		&& vendor/bin/mago lint --minimum-fail-level=warning \
		&& vendor/bin/mago analyze \
		&& vendor/bin/phpstan analyse --no-progress'

## Format PHP and apply the safe lint fixes.
fix:
	$(PHP_RUN) sh -c 'vendor/bin/mago fmt && vendor/bin/mago lint --fix'
