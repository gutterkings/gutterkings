---
status: accepted; instance lifecycle superseded by [ADR-0005](0005-deploy-from-ci-through-the-scaleway-registry.md)
date: 2026-12-19
decision-makers: vdebes
consulted: Claude (AI assistant), providers' pricing pages and third-party price aggregators
informed: contributors
---

# Host the game on a single Scaleway DEV1-S instance

## Context and Problem Statement

The first milestone is a walking skeleton: a welcome page on
`gutterkings.dev`, deployed by CI, with infrastructure described in
OpenTofu. The application is a containerised web stack with a relational
database, running the same images as in local development. Early traffic
is tiny — two players is a success — but the host must allow growth.
Which provider hosts the game?

## Decision Drivers

* Can be ordered **now**: the walking skeleton is due this weekend.
* Lowest monthly cost that still runs the whole stack.
* Mature OpenTofu provider; every resource created and destroyed as code.
* Full control of the machine: any container, any service.
* A growth path: bigger machine, and later a managed database inside the
  same provider, so the application and its database stay close.
* European host preferred, not mandatory.

## Considered Options

* Scaleway DEV1-S
* Hetzner Cloud CX23 / CAX11
* Oracle Cloud Always Free (Ampere A1)
* Contabo Cloud VPS 10
* DigitalOcean, Vultr, Linode, UpCloud
* AWS / Google Cloud
* OVHcloud VPS
* Infomaniak VPS Lite

## Decision Outcome

Chosen option: "Scaleway DEV1-S", because it is the cheapest option that
satisfies every driver at once: orderable today, official OpenTofu provider,
full control of a VM, and a managed database in the same infrastructure
when needed. Cheaper offers were either not orderable or carried risks a
public demonstrator cannot afford.

Details:

* One DEV1-S instance (2 vCPU, 2 GB RAM) in Paris, running the
  containerised stack. Images and assets are built in CI, never on the
  server.
* DNS stays at the registrar (OVHcloud, free with the domain), managed with
  the OVH OpenTofu provider. Scaleway DNS (about €5/month per zone) is not
  needed.
* Until there is something to show, the instance is created and destroyed
  per work session with OpenTofu; once the demonstrator is public, it runs
  24/7.

### Consequences

* Good, because the walking skeleton can be deployed immediately.
* Good, because one provider covers compute, object storage, registry and,
  later, a managed database, with one OpenTofu provider.
* Good, because scaling up is a change of `commercial_type` in OpenTofu.
* Bad, because 2 GB of RAM is tight: the stack fits (estimated 1–1.2 GB,
  to be measured), but leaves little room for extra services.
* Bad, because Scaleway's larger instances cost about 3–4 times Hetzner's
  at equal RAM (4 GB: €14.74 vs €5.99; 8 GB: €31.27 vs €8.99, excl. VAT).
  If the game needs much more memory, moving host must be reconsidered —
  made cheaper by having everything as code and in containers.

### Confirmation

* `tofu plan` runs in CI on every pull request.
* The walking skeleton is reached when CI deploys the welcome page to
  `gutterkings.dev` on this instance.
* Memory use is measured (`docker stats`) once the full stack runs; this
  ADR is revisited if 2 GB is not enough.

## Pros and Cons of the Options

Prices per month, excluding VAT unless stated, as found on 2026-12-19.
Most come from third-party aggregators and must be checked when ordering.

### Scaleway DEV1-S

* Good, because orderable now, French provider, official OpenTofu provider.
* Good, because managed databases, object storage and registry are
  available in the same provider.
* Neutral, because €6.55 for the instance, about €10.90 with IPv4 and disk.
* Bad, because only 2 GB of RAM, and expensive higher tiers.

### Hetzner Cloud CX23 / CAX11

* Good, because cheapest serious option: 2 vCPU, 4 GB for €5.99 / €6.49
  with IPv4 (official page).
* Good, because mature OpenTofu provider; resizing in place.
* Bad, because **not orderable**: every shared-vCPU plan was marked
  "This product is currently unavailable" on the official pages on
  2026-12-19, reportedly since autumn 2026, with no restock date.
* Bad, because no managed database.

### Oracle Cloud Always Free

* Good, because free: 2 Arm OCPUs and 12 GB of RAM, official provider.
* Bad, because idle instances are reclaimed (CPU, network and memory below
  20% over 7 days) — a turn-based game with two players is idle most of the
  time.
* Bad, because of reported sudden account terminations: too fragile for a
  public demonstrator.

### Contabo Cloud VPS 10

* Good, because a lot of RAM for about €5.50.
* Bad, because known for variable performance, monthly rather than hourly
  billing, and a less mature OpenTofu provider (not verified).

### DigitalOcean, Vultr, Linode, UpCloud

* Good, because official providers and good tooling.
* Bad, because more expensive for the same RAM (about $10–12 for 2 GB).

### AWS / Google Cloud

* Good, because the most widely known platforms.
* Bad, because the most expensive (about $12–13 for 2 GB, plus public IPv4
  and egress charges).

### OVHcloud VPS

* Good, because the domain is already there.
* Bad, because a VPS is ordered as a subscription, not created and
  destroyed like a cloud instance: poor fit for infrastructure as code.

### Infomaniak VPS Lite

* Good, because cheap (about €5.40) and European.
* Bad, because no cloud API; their OpenStack Public Cloud is more
  expensive.

## More Information

Sources, read on 2026-12-19:

* Hetzner Cloud:
  [Cost-Optimized](https://www.hetzner.com/cloud/cost-optimized/),
  [Regular Performance](https://www.hetzner.com/cloud/regular-performance/)
* [Scaleway prices](https://stackrates.ai/hosting/scaleway/) (API read
  2026-11-06)
* [Hetzner 2026 price increases](https://northflank.com/blog/hetzner-cloud-server-price-increases)
* [Oracle Free Tier](https://www.epifive.com/blog/oracle-cloud-always-free-tier-what-you-get)
* [Multi-provider comparison](https://jesusiniesta.es/blog/best-vps-hosting-2026)

Revisit when: memory use exceeds what DEV1-S offers, Hetzner becomes
orderable again and the RAM need grows, or a managed database is needed.
Related: CDN and anti-DDoS (e.g. Cloudflare) deferred until the game opens
to the public.
