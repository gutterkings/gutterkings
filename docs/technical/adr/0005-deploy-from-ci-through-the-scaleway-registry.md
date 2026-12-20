---
status: accepted
date: 2026-12-20
decision-makers: vdebes
consulted: Claude (AI assistant), Scaleway documentation and pricing pages
informed: contributors
---

# Deploy from CI through the Scaleway registry, power the server off between sessions

## Context and Problem Statement

The walking skeleton needs CI to put each tested commit of `main` on the
game server ([ADR 0002](0002-host-on-scaleway.md)), whose infrastructure is
described with OpenTofu ([ADR 0004](0004-infrastructure-as-code-with-opentofu.md)).
Images are built in CI, never on the server. Where does the production image
go between CI and the server, how does CI reach the server, and what happens
to the server between work sessions while there is nothing to show yet?

## Decision Drivers

* Each deployment runs exactly the image that passed the tests.
* No secret in an image, a command line or the repository; pull requests
  never see a production secret.
* Least privilege: each key reaches only what its job needs.
* Low cost while the server is only used on some weekends.
* A stable IP and certificate: Let's Encrypt issues at most 5 certificates
  per exact set of names per 7 days.
* Simple enough to explain in a few lines.

## Considered Options

* Registry: Scaleway Container Registry, GitHub Container Registry (GHCR),
  or no registry (build on the server, or `docker save` over SSH).
* Lifecycle between sessions: power off, destroy and recreate, or keep
  running.

## Decision Outcome

Chosen options: "Scaleway Container Registry" and "power off between
sessions", because the registry sits next to the server in the same
provider and OpenTofu describes it, and powering off cuts the compute cost
while keeping the IP, the disk and the certificate.

Details:

* A public namespace `rg.fr-par.scw.cloud/gutterkings`, described in
  OpenTofu. The image holds only the AGPL code; secrets are given at run
  time. The server pulls without credentials.
* CI deploys on `main` only, after the tests and the lint pass, in a GitHub
  environment `production` restricted to `main`. It holds the CI secrets:
  a registry key limited to the registry of the project, an SSH key for the
  `deploy` user, and the application secrets.
* The deploy job pushes the image tagged with the commit SHA and `latest`,
  copies the Compose files, writes the secrets to a private `.env` through
  SSH standard input, runs `docker compose pull` and `up --wait` with the
  image of the commit, then checks `https://gutterkings.dev/health`.
* The server's SSH host key is pinned in `infra/ssh/known_hosts`.
* `make server-stop` and `make server-start` set the OpenTofu variable
  `server_state`. Power-off stops compute billing; the local disk and the
  flexible IP stay billed. Standby is never used: it is billed as running.
  This supersedes the "created and destroyed per work session" line of
  ADR 0002.

### Consequences

* Good, because every deployment names an exact, tested build.
* Good, because the registry key cannot touch the server, the storage or
  the OpenTofu state, and no production secret reaches a pull request.
* Good, because the server costs about €4.30 a month powered off instead of
  about €10.90 running (excl. VAT); with about twenty hours of work a month,
  about €4.60.
* Good, because the IP, the DNS record, the database and the certificate
  survive a power-off.
* Bad, because `gutterkings.dev` is offline between sessions, and starting
  the server takes a few minutes: Scaleway archives the local disk on
  power-off and restores it on start.
* Bad, because a push while the server is off makes the deploy job fail;
  re-run it after `make server-start`.
* Bad, because `make tofu-apply` starts the server too (its default state is
  `started`).
* Bad, because the CI SSH key logs in as `deploy`, who can run Docker and
  so has root power on the server. Acceptable for one server and one
  maintainer; restrict it (forced command) if more people get the right to
  deploy.

### Confirmation

* The deploy job ends with `https://gutterkings.dev/health` answering
  `200` with the database reachable.
* `docker pull rg.fr-par.scw.cloud/gutterkings/app:latest` works without
  logging in, and the image contains no `infra/` directory.
* zizmor, in its strictest persona, reports no secret used outside an
  environment.
* After `make server-stop`, the Scaleway console shows the server
  stopped, not in standby.

## Pros and Cons of the Options

Prices excluding VAT, read on 2026-12-20; they rise on 2027-01-01.

### Scaleway Container Registry

* Good, because in the same provider as the server, managed with OpenTofu.
* Good, because public images are free up to 75 GB; private ones cost
  €0.027/GB/month.
* Bad, because one more key to manage, kept in the `production` environment.

### GitHub Container Registry

* Good, because CI authenticates with its built-in token: no extra key.
* Bad, because the registry lives outside the infrastructure described in
  OpenTofu, and the server's provider gives no locality benefit.

### No registry

* Good, because nothing to create.
* Bad, because building on the server contradicts ADR 0002 and strains its
  2 GB of RAM; copying an image archive over SSH sends about 300 MB per
  deployment and keeps no history of builds.

### Power off between sessions

* Good, because compute billing stops (DEV1-S €0.00898/hour).
* Good, because the IP and the certificate are kept.
* Bad, because the disk (€0.000049/GB/hour) and the IP (€0.005/hour) are
  still billed, and the site is offline.

### Destroy and recreate

* Good, because nothing is billed but the IP, if it is kept.
* Bad, because the database is lost every time, and each recreation needs a
  new certificate, close to the Let's Encrypt limit on busy weekends.

### Keep running

* Good, because the site is always online.
* Bad, because about €6 a month more, for a site that shows nothing yet.

## More Information

Sources, read on 2026-12-20:

* [Understanding Scaleway Instance pricing](https://www.scaleway.com/en/docs/instances/reference-content/understanding-instance-pricing/)
* [How to power off your Instance](https://www.scaleway.com/en/docs/instances/how-to/power-off-instance/)
* [Instances FAQ](https://www.scaleway.com/en/docs/faq/instances/)
* [Virtual Instances pricing](https://www.scaleway.com/en/pricing/virtual-instances/)
* [Pricing update for 2027](https://www.scaleway.com/en/blog/navigating-the-hardware-supercycle-and-impact-on-scaleway-pricing/)

Revisit when the demonstrator has something to show: then the server runs
around the clock, as ADR 0002 planned.
