# ADR-002 — Local SQLite persistence

Status: accepted. See [issue #1](https://github.com/IsolaniChess/isolani-test-1/issues/1).

## Context and problem

A venue can lose connectivity. Organizers must still be able to work.

## Alternatives

`<fill text here>`

## Decision and rationale

Use local SQLite as the source of truth. Drift supplies typed queries,
reactive streams and schema migrations. Generate UUIDs locally so records
can be created without contacting a server.

## Consequences

Store creation and update timestamps in UTC. Preserve deletions with
`deletedAt` for future sync. Version and test [schema migrations](../../README.md#changing-the-database-schema).

Check [compatibility](../BREAKING_CHANGES.md) when changing serialized values,
even if the table definitions stay the same.

## Revisit when

Sync introduces requirements for concurrent changes or conflict resolution.
