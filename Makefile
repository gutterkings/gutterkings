# Tools run in pinned Docker images: no local install, same versions in CI.
RUMDL_IMAGE  := ghcr.io/rvben/rumdl:0.4.2
LYCHEE_IMAGE := lycheeverse/lychee:0.24.2
ZIZMOR_IMAGE := ghcr.io/zizmorcore/zizmor:1.33.1
TOFU_IMAGE   := ghcr.io/opentofu/opentofu:1.13.12
DOCKER_RUN   := docker run --rm --user $$(id -u):$$(id -g) --volume "$(CURDIR)":/work --workdir /work
# PHP tools are Composer dev dependencies: they run in the development image.
# GITHUB_TOKEN, when set (CI), lets Mago download its binary without rate limits.
PHP_RUN      := docker compose run --rm --no-deps -T --env GITHUB_TOKEN php

.PHONY: hooks lint lint-markdown lint-links lint-workflows lint-php fix tofu-init tofu-plan tofu-apply tofu-fmt server-stop server-start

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

# OpenTofu reads its secrets from infra/.env, ignored by git. Only variable
# names appear on the docker command line; values come from the environment.
TOFU_ENV  := SCW_ACCESS_KEY SCW_SECRET_KEY SCW_DEFAULT_PROJECT_ID SCW_DEFAULT_REGION \
	SCW_DEFAULT_ZONE AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY OVH_ENDPOINT \
	OVH_APPLICATION_KEY OVH_APPLICATION_SECRET OVH_CONSUMER_KEY TF_VAR_state_passphrase
TOFU_RUN  := set -a && . ./infra/.env && set +a && docker run --rm --interactive $$(test -t 0 && echo --tty) \
	$(foreach v,$(TOFU_ENV),--env $(v)) \
	--user $$(id -u):$$(id -g) --volume "$(CURDIR)/infra":/work --workdir /work $(TOFU_IMAGE)

## Extra OpenTofu arguments, e.g. make tofu-apply ARGS=-auto-approve
ARGS ?=

## Download providers and connect to the state bucket (once per clone).
tofu-init:
	$(TOFU_RUN) init $(ARGS)

## Show what OpenTofu would change.
tofu-plan:
	$(TOFU_RUN) plan $(ARGS)

## Apply the changes (asks for confirmation).
tofu-apply:
	$(TOFU_RUN) apply $(ARGS)

## Power the server off between work sessions (ADR 0005): compute billing stops,
## the disk and the IP are kept.
server-stop:
	$(TOFU_RUN) apply -var server_state=stopped $(ARGS)

## Power the server back on; it takes a few minutes.
server-start:
	$(TOFU_RUN) apply -var server_state=started $(ARGS)

## Format the OpenTofu files.
tofu-fmt:
	$(DOCKER_RUN) $(TOFU_IMAGE) fmt -recursive infra
