# ADR-001 — Flutter target platforms

Status: accepted. [Issue #44](https://github.com/IsolaniChess/isolani-test-1/issues/44) adds mobile support to the desktop scope of [issue #1](https://github.com/IsolaniChess/isolani-test-1/issues/1).

## Context and problem

Organizers and arbiters need to manage tournaments across devices, including
at venues with unreliable connectivity.

## Alternatives

`<fill text here>`

## Decision and rationale

Use Flutter stable and Dart to share tournament logic and UI. Design for
Windows, macOS and Linux first. Android and iOS must also build and run
on phones and tablets. A [web client](../FEATURE_PROPOSALS.md#web-client)
remains a future goal. A public results website would be a separate project.

## Consequences

Support touch, mouse and keyboard input across screen sizes. Keep platform
differences in storage and window management behind shared interfaces.
Preserve offline operation on every target. See the [current implementation](../SLICE.md)
for build coverage.

## Revisit when

The supported platforms change.
