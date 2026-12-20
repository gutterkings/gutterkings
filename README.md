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
