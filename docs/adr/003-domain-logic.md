# ADR-003 — Local tournament logic

Status: accepted. The boundary applies to future pairing and tiebreak work.

## Context and problem

Tournament calculations must work offline and be testable independently of
screen interactions.

## Alternatives

`<fill text here>`

## Decision and rationale

Run pairing and tiebreak calculations locally behind replaceable interfaces.
This lets tests exercise [tournament rules](../TOURNAMENT_RULES.md) with
known inputs independently of the UI and database.

## Consequences

Keep calculations out of widgets and Drift queries. Use repository
interfaces for persistence. Specific algorithms remain undecided.

## Revisit when

`<fill text here>`
