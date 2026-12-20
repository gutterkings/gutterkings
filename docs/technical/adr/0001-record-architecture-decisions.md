---
status: accepted
date: 2026-12-19
decision-makers: vdebes
consulted: Claude (AI assistant)
informed: contributors
---

# Record architecture decisions as MADR files in the repository

## Context and Problem Statement

Gutter Kings is a public software-factory demonstrator: humans and AI agents
both make and implement decisions. Decisions explained only in a PR thread,
a chat or someone's head get lost, and agents cannot reuse them. How do we
record significant decisions so that both humans and agents can find,
understand and follow them?

## Decision Drivers

* The reasoning behind a decision must be readable by a newcomer, not only
  the outcome.
* AI agents working on the repo must find decisions in plain files, with a
  predictable structure.
* Writing a decision must stay cheap, or it will not be done.
* Every decision record must have the same structure, whoever writes it.

## Considered Options

* MADR (Markdown Architectural Decision Records)
* Michael Nygard's original ADR format
* Y-statements
* No ADRs: rely on PR descriptions and issues

## Decision Outcome

Chosen option: "MADR", because it is a widely known standard whose explicit
"Decision Drivers" and "Considered Options" sections show *why* an option
won, which the Nygard format leaves implicit, and it is plain Markdown that
agents read without tooling.

Rules:

* ADRs live in `docs/technical/adr/`, named `NNNN-short-title.md`,
  numbered sequentially. Every new ADR starts from
  [`adr-template.md`](adr-template.md).
* **Scope: technical decisions only** — architecture, infrastructure,
  tooling, the factory itself. Game rules, game features and product
  decisions (what to build, scope, priorities) are not ADRs; where they are
  recorded is decided separately, when the first one needs recording.
* Written in English.
* **When to write one.** A decision gets an ADR when it is hard to reverse,
  shapes the structure of the system or of the factory, and had real
  alternatives. Small choices and implementation details go in the ADR they
  belong to, a code comment or the PR description — not in their own ADR.
* **When it lands.** An ADR is added together with the first code that
  applies it (same commit or same pull request), so the why sits next to
  the how. A decision may land ahead of its code when it unblocks that
  code.
* **Dates.** `date` is the day the decision was made. Decisions taken before
  this repository existed are recorded later, with their original date,
  when the code that applies them arrives.
* **Immutability.** An accepted ADR is not rewritten. A change of mind is a
  new ADR; the old one becomes `superseded by` the new one. Fixing typos and
  broken links is allowed.
* **Transparency.** `consulted` names the AI assistants involved, like any
  other participant.

### Consequences

* Good, because decisions and their trade-offs are public, versioned and
  reviewed like code.
* Good, because agents get a stable place and format to read before acting.
* Bad, because each significant decision costs a short write-up; the "when
  to write one" rule keeps this cost bounded.

### Confirmation

Reviewers check that a PR introducing a significant decision includes its
ADR, and that the ADR follows the template.

## Pros and Cons of the Options

### MADR

* Good, because it makes drivers and rejected options explicit.
* Good, because it is a recognised standard with a ready template.
* Neutral, because it is longer than Nygard's format; optional sections can
  stay short.

### Nygard's original format

* Good, because it is the shortest (Context, Decision, Consequences).
* Bad, because rejected alternatives and decision criteria are not
  required, so they tend to disappear.

### Y-statements

* Good, because one sentence per decision is very cheap.
* Bad, because a single sentence cannot hold the trade-offs this project
  wants to show.

### No ADRs

* Good, because it costs nothing upfront.
* Bad, because reasoning scatters across PRs and issues and is hard for
  agents and newcomers to find.

## More Information

* [MADR](https://adr.github.io/madr/)
* Michael Nygard,
  ["Documenting Architecture Decisions"](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
  (2011)
