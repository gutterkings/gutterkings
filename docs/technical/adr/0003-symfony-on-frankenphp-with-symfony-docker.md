---
status: accepted
date: 2026-12-20
decision-makers: vdebes
consulted: Claude (AI assistant), the symfony-docker documentation
informed: contributors
---

# Build the application with Symfony on FrankenPHP, from the symfony-docker template

## Context and Problem Statement

The walking skeleton must go through the real architecture, not a static
page: application framework, web server, HTTPS, database, and the same
container images in development, CI and production. Later, the game needs
real-time updates pushed to players. Which application stack, and how is it
packaged?

## Decision Drivers

* One container image, identical in development, CI and production.
* HTTPS without manual certificate handling.
* Real-time push to the browser available without an extra service.
* Small memory footprint: production runs on a 2 GB instance
  ([ADR 0002](0002-host-on-scaleway.md)).
* A maintained starting point rather than a hand-written Docker setup.

## Considered Options

* Symfony on FrankenPHP, from the `dunglas/symfony-docker` template
* Symfony on PHP-FPM behind Nginx, with a hand-written Docker setup
* Symfony served by the Symfony CLI, without Docker

## Decision Outcome

Chosen option: "Symfony on FrankenPHP, from the `dunglas/symfony-docker`
template", because it meets every driver out of the box: one service that
is web server, PHP runtime and Mercure hub at once, automatic HTTPS through
Caddy, and a slim, rootless production image.

Details:

* Symfony 8.2 on PHP 8.5, image based on `dunglas/frankenphp:1-php8.5`.
* `compose.yaml` is shared; `compose.override.yaml` adds development
  settings, `compose.prod.yaml` production settings.
* PostgreSQL and Mercure are added through their Symfony Flex recipes when
  first needed (`symfony/orm-pack`, `symfony/mercure-bundle`).
* Template documentation is not copied; it stays upstream. Template updates
  are imported with `template-sync`, as the template recommends.
* Production images are built in CI and pulled by the server, not built on
  it as in the template's deployment guide.

### Consequences

* Good, because one container replaces a web server, a PHP-FPM pool and a
  separate Mercure hub.
* Good, because the stack was tried locally on 2026-12-20: the production
  image (287 MB) starts healthy as `www-data` and uses 85 MiB of RAM idle.
* Neutral, because the project follows the template's layout and choices;
  diverging from them makes `template-sync` updates harder.
* Bad, because FrankenPHP is younger and less widespread than PHP-FPM with
  Nginx: fewer answers to find when something breaks.
* Bad, because ports 80 and 443 must be free locally; otherwise set
  `HTTP_PORT`, `HTTPS_PORT` and `HTTP3_PORT`.

### Confirmation

* CI builds the images and checks that the application answers.
* The walking skeleton serves the welcome page from the production image.

## Pros and Cons of the Options

### Symfony on FrankenPHP, from `dunglas/symfony-docker`

* Good, because maintained (last commit 2026-12-17), MIT-licensed, with CI
  and production Compose files included.
* Good, because worker mode, HTTP/3 and Mercure come with the server.
* Bad, because a development volume reused by the production image fails
  with a permission error on `caddy_data` (seen locally; recreate the
  volumes).

### Symfony on PHP-FPM behind Nginx, hand-written

* Good, because the most common and best documented PHP setup.
* Bad, because two or three services to configure, TLS to handle and a
  separate Mercure hub, all maintained by hand.

### Symfony CLI, without Docker

* Good, because the quickest start on a developer machine.
* Bad, because development and production would differ: no image to ship.

## More Information

* [symfony-docker](https://github.com/dunglas/symfony-docker), read on
  2026-12-20: README and the documents on production, troubleshooting,
  extra services and updating.
* [FrankenPHP](https://frankenphp.dev)
