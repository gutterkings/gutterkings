---
# Copy this file to NNNN-short-title.md (next free number, kebab-case title).
# Rules for when and how to write an ADR: see 0001-record-architecture-decisions.md.
status: "{proposed | accepted | rejected | deprecated | superseded by ADR-NNNN (link to the new ADR)}"
date: {YYYY-MM-DD — date the decision was made, not the date it was written down}
decision-makers: {who decided}
consulted: {who or what was consulted — people, AI assistants, documentation}
informed: {who needs to know}
---

# {Short title: the problem solved and the solution found}

## Context and Problem Statement

{Two or three sentences: the situation, the forces at play, and the question
to answer. Phrase the question explicitly if possible.}

## Decision Drivers

* {Driver 1, e.g. a constraint, a quality to protect, a deadline}
* {Driver 2}

## Considered Options

* {Option 1}
* {Option 2}
* {Option 3}

## Decision Outcome

Chosen option: "{Option N}", because {justification tied to the decision
drivers: which driver it satisfies, which one it beats the others on}.

### Consequences

* Good, because {positive consequence}
* Bad, because {negative consequence, accepted trade-off}

### Confirmation

{How we will know the decision is implemented and holds: a check in CI, a
review, a measurement, a date to revisit.}

## Pros and Cons of the Options

### {Option 1}

* Good, because {argument}
* Neutral, because {argument}
* Bad, because {argument}

### {Option 2}

* Good, because {argument}
* Bad, because {argument}

## More Information

{Links to sources (with the date they were read), related ADRs, conditions
under which this decision should be revisited.}

<!-- Based on MADR 4 (https://adr.github.io/madr/), released under MIT and CC0. -->
