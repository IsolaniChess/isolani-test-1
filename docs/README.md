# Documentation

Start with [AGENTS.md](../AGENTS.md). Use the task and path columns below to
choose what to read. Check the [decision index](adr/README.md) for relevant ADRs.

| Status | How to use it |
|---|---|
| implemented | Describes current behavior. Correct the doc if the code differs. |
| accepted | Follow the decision. A document can describe work still to be built. |
| draft | Follow the working rules until revised. A placeholder leaves a question open. |
| proposal | Consider the idea. Confirm scope in an issue before implementing it. |

## Docs

| Doc | Status | Read it when you | Covers |
|---|---|---|---|
| [Product vision](PROJECT_VISION.md) | draft | Define the audience, experience or scope | — |
| [Implementation plan](IMPLEMENTATION_PLAN.md) | draft | Set first-release acceptance criteria | — |
| [Breaking changes](BREAKING_CHANGES.md) | accepted | Change shared behavior, interfaces or stored formats, or prepare a release | `lib/`, `drift_schemas/` |
| [Architecture](ARCHITECTURE.md) | accepted | Change module boundaries or data flow | `lib/core/data/`, `lib/core/models/`, `lib/app.dart` |
| [Tournament rules](TOURNAMENT_RULES.md) | draft | Work on results, scoring, pairing or tiebreaks | `lib/core/models/game.dart`, `lib/core/models/scoring.dart`, `lib/core/models/tournament.dart` |
| [Current implementation](SLICE.md) | implemented | Run, test or build the app, or check what works | `lib/features/`, `test/`, `.github/`, `lib/main.dart` |
| [Navigation](NAVIGATION.md) | implemented | Change routes, the shell or shortcuts | `lib/core/routing/`, `lib/core/ui/`, `lib/core/platform.dart` |
| [Feature proposals](FEATURE_PROPOSALS.md) | proposal | Explore possible features or workflows | — |
| [Repository structure](REPOSITORY_STRUCTURE.md) | accepted | Add directories or change tracking rules | `.gitignore` |

## Keeping docs current

Update the relevant docs and ADRs with the change, or state "no doc impact"
in the PR. Keep each fact in one place. Link to [setup](../README.md#setup),
[toolchain files](SLICE.md#toolchain) and the [project board](https://github.com/orgs/IsolaniChess/projects/1)
for instructions, versions and progress. Separate existing behavior from plans.

## Checks

Check relative links, anchors and paths. Match each document's status to its
index entry. Keep each doc under 16 KiB and AGENTS.md under 6 KiB.
