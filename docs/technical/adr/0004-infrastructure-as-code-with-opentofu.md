---
status: accepted
date: 2026-12-20
decision-makers: vdebes
consulted: Claude (AI assistant), the OpenTofu documentation
informed: contributors
---

# Describe the infrastructure as code with OpenTofu

## Context and Problem Statement

The game runs on a Scaleway instance with its DNS record at OVHcloud
([ADR 0002](0002-host-on-scaleway.md)). Every resource must be reproducible,
reviewable in a diff and changeable from a laptop or from CI. Which tool
describes the infrastructure, and where does it keep its state?

## Decision Drivers

* Open-source licence, no vendor lock-in on the tool itself.
* Mature providers for Scaleway and OVHcloud.
* State shared between a laptop and CI, safe from concurrent changes.
* Secrets in the state (keys, addresses) never readable by the storage
  provider.

## Considered Options

* OpenTofu
* Terraform
* Pulumi
* Scripts against the providers' CLIs

## Decision Outcome

Chosen option: "OpenTofu", because it is open source under the Linux
Foundation, reads the same providers as Terraform, and encrypts its state
natively.

Details:

* Configuration in `infra/`, run in the official OpenTofu image through
  `make tofu-init`, `make tofu-plan` and `make tofu-apply`.
* State in the Scaleway bucket `gutterkings-tofu-state` (`fr-par`, one zone,
  versioning on), locked with a lock file in the same bucket
  (`use_lockfile`). The bucket is the only resource created by hand: a tool
  cannot create the bucket that holds its own state.
* State and plan files are encrypted client-side (PBKDF2 passphrase,
  AES-GCM), so the bucket only stores ciphertext; unencrypted state is
  refused (`enforced`).
* Credentials and the passphrase come from environment variables, read
  locally from `infra/.env` (ignored by git) and in CI from GitHub Secrets;
  a password manager holds the originals.
* API keys have least privilege: the Scaleway key is limited to the
  project, the OVHcloud token to the DNS zone of the game.

### Consequences

* Good, because the whole infrastructure is in the repository and changes
  go through a plan.
* Good, because a stolen copy of the bucket reveals nothing without the
  passphrase.
* Bad, because losing the passphrase makes the state unreadable: the
  infrastructure must then be imported again.
* Neutral, because Terraform modules and documentation mostly apply
  unchanged.

### Confirmation

* `tofu plan` shows no change after an apply.
* The state object in the bucket is not readable as JSON.

## Pros and Cons of the Options

### OpenTofu

* Good, because open source (MPL 2.0), with native state encryption.
* Bad, because a smaller community than Terraform.

### Terraform

* Good, because the most widely used tool of its kind.
* Bad, because the Business Source License since 2023 restricts some uses,
  and state encryption needs an external service.

### Pulumi

* Good, because infrastructure in a general-purpose language.
* Bad, because a second language for a small configuration, and its state
  service is a hosted product by default.

### Scripts against the providers' CLIs

* Good, because nothing to learn.
* Bad, because no state, no plan and no drift detection.

## More Information

* [OpenTofu state encryption](https://opentofu.org/docs/language/state/encryption/)
* [OpenTofu S3 backend](https://opentofu.org/docs/language/settings/backends/s3/)
