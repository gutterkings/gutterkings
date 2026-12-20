# gutterkings

[![CI](https://github.com/gutterkings/gutterkings/actions/workflows/ci.yaml/badge.svg)](https://github.com/gutterkings/gutterkings/actions/workflows/ci.yaml)

Gutter Kings — a game of mobs and sorcery. A software-factory demonstrator.

## Getting started

Requires Docker Compose (v2.10+) and `make`.

```console
make hooks                          # once per clone: lint before each commit
docker compose build --pull         # build the development image
docker compose up --wait            # start the stack
```

Then open <https://localhost> and accept the auto-generated certificate.
If ports 80 or 443 are taken on your machine, pick others:

```console
HTTP_PORT=8080 HTTPS_PORT=8443 HTTP3_PORT=8443 docker compose up --wait
```

Stop with `docker compose down --remove-orphans`.

The stack comes from the
[symfony-docker](https://github.com/dunglas/symfony-docker) template; see
[ADR 0003](docs/technical/adr/0003-symfony-on-frankenphp-with-symfony-docker.md).

## Infrastructure

The game server, its IP and its DNS record are described with OpenTofu in
`infra/`; see
[ADR 0004](docs/technical/adr/0004-infrastructure-as-code-with-opentofu.md).

```console
cp infra/.env.dist infra/.env   # then fill it from the password manager
make tofu-init                  # once per clone
make tofu-plan                  # what would change
make tofu-apply                 # apply, after confirmation
```

Every push to `main` that passes the checks is deployed to `gutterkings.dev`
by CI; see
[ADR 0005](docs/technical/adr/0005-deploy-from-ci-through-the-scaleway-registry.md).
Until there is something to show, the server is powered off between work
sessions:

```console
make server-start               # before a session; takes a few minutes
make server-stop                # after it
```
