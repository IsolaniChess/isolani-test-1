# Breaking changes and compatibility

Status: accepted. This policy applies to changes on `dev` and to releases.

## What needs an entry

Record a change when an existing workflow stops working, stored data needs
conversion, or another feature or open PR must adapt to a changed contract.
A private refactor with all callers updated and no observable impact needs
no entry. Check consumers across features, including imports, exports,
routes, repository interfaces and persisted values.

## Before the first public release

Prefer a clean implementation. Remove obsolete code and update callers,
tests and documentation together. Avoid compatibility wrappers, aliases and
fallbacks unless a concrete consumer needs them. An existing test can change
when the agreed behavior changes.

Get explicit approval before removing or breaking agreed functionality.
Call out incompatible changes to development databases before merging.
Never silently discard real data or reset a user's database. Follow the
[schema migration steps](../README.md#changing-the-database-schema) for
table changes.

## From the first public release

Internal APIs remain open to refactoring. Preserve data from released versions
through tested migrations. Where a format changes, load a fixture written
by the previous version and verify the resulting records. A round trip with
the current code alone cannot catch every incompatibility.

For example, the [tiebreak converter](../lib/core/data/database/converters.dart)
stores enum names. A rename can make existing rows unreadable even when the
SQL schema stays the same. Test the old stored name and its intended meaning.

## Recording a change

Add an entry under **Unreleased** in the same PR. Summarize the impact and
required action in the PR description so agents working on other branches
can identify affected callers. At release, move the entries under the
released version heading. Keep previous release sections.

Use this format for each entry.

- **Change and reference** — What changed, with a link to the issue, PR or commit.
- **Affected features and versions** — Which workflows, callers or saved data are affected.
- **Required action** — How to update callers or migrate data, including any approval for a destructive step.
- **Verification** — Which test or manual check demonstrates the intended behavior.

## Unreleased

No breaking changes recorded.
