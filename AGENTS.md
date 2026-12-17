# Agent instructions for Isolani

Read the [docs index](docs/README.md), the docs for your task and any named in the issue.

- Never install host software. If required, stop and explain what is missing and why.
- Prefer small, tested changes. Keep the app usable offline at the venue.
- Verify third-party licenses before reuse or redistribution.
- Never commit real player data, personal databases, credentials, generated Dart files or build caches.

## Product and stack

- Use Flutter stable. Design for Windows, macOS and Linux first. Support Android and iOS phones and tablets (#44). Web is [future work](docs/FEATURE_PROPOSALS.md). Keep public results in a separate website project.
- Use Riverpod, go_router and Drift with local SQLite. See [architecture](docs/ARCHITECTURE.md). Update this if [issue #1](https://github.com/IsolaniChess/isolani-test-1/issues/1) changes these decisions.
- Defer sync to M4. Leave servers, accounts and rating calculations out for now. Put server-dependent behavior behind interfaces with local or fake implementations.
- Generate UUIDs on the client. Use UTC for `createdAt` and `updatedAt`, and soft-delete with `deletedAt`.
- Keep pairing and tiebreak logic local, independently testable and behind replaceable interfaces such as `PairingEngine`.

## Repository and documentation

- Follow the [repository layout](docs/REPOSITORY_STRUCTURE.md) and the status rules in the docs index.
- Update affected docs or say "no doc impact" in the PR. Flag deviations and uncertainty.
- Keep versions in project files and progress in GitHub. Avoid counts, verification dates, local paths and reliance on chat history.

## Breaking changes

**Current phase — pre-release development.** Stay in this phase until the user explicitly directs a change here.

- Breaking changes are explicitly permitted.
- Do not maintain backward compatibility with previous development versions unless explicitly requested.
- Do not introduce compatibility layers, legacy aliases, fallback implementations, deprecated APIs or database migrations solely to support previous development versions.
- Remove obsolete implementations when replacing functionality.
- Update affected callers, tests and documentation together.
- Never silently destroy real user data.
- Get approval to drop agreed functionality or impose lasting compatibility rules.
- Record breaks in the [register](docs/BREAKING_CHANGES.md) and PR.

## Commands

```sh
flutter pub get
dart run build_runner build
flutter devices
flutter run -d windows  # replace windows with a listed device ID
dart format .
flutter analyze
flutter test
```

Regenerate after cloning or changing annotated code. Follow the [schema steps](README.md#changing-the-database-schema) for table changes.

## GitHub workflow

Use [IsolaniChess/isolani-test-1](https://github.com/IsolaniChess/isolani-test-1)
and its [board](https://github.com/orgs/IsolaniChess/projects/1).
Milestones run from M1 Foundation through M2 Core tournament flow, M3 Polish
& sharing and M4 Sync & publishing.

Use one thread and branch per issue. For "do #N" follow these steps.

1. Read `gh issue view N` and report unmet dependencies before starting.
2. Move the card to **In progress** and assign `staidigital`.
3. Fetch origin and branch from `origin/dev` as `<N>-<short-slug>`. Use `chore/<short-slug>` for small changes without an issue.
4. Implement and test the acceptance criteria. Tick them off. File follow-ups separately with `area:` and `priority:` labels and a milestone.
5. Pass `flutter analyze`, `flutter test` and `dart format --output=none --set-exit-if-changed .`. Commit, push and report back. Wait for the user to request a PR.
6. On request, open a PR into `dev` with `Closes #N`, a summary and omissions. Move to **In review**. Leave review and merge to the user. Merge closes the issue and moves it to Done.

### Branches

- Merge `origin/dev` to resolve conflicts on pushed branches. Never rebase them.
- Verify merge with `gh pr view <branch> --json state` before local deletion (`git branch -D <branch>` after squash). Start fresh for follow-ups.
- Only open release PRs from `dev` to `main` on explicit request. Follow the [release rules](README.md#branches).

### Moving a card on the board

```sh
# Set N to the issue number and OPTION to a status ID below.
ITEM=$(gh project item-list 1 --owner IsolaniChess --format json --limit 200 \
  --jq '.items[] | select(.content.number == '"${N:?}"') | .id')

gh project item-edit --project-id PVT_kwDOBz8rOc4Bv1Zu --id "${ITEM:?}" \
  --field-id PVTSSF_lADOBz8rOc4Bv1Zuzht0Ejw --single-select-option-id "${OPTION:?}"
```

| Status | Option id |
|---|---|
| Backlog | `2a52606d` |
| Ready | `a8596e28` |
| In progress | `8c2af430` |
| In review | `6ff27bfe` |
| Done | `2f1ce886` |

## Conventions

- Access data through repository providers. Keep database queries out of widgets.
- Build screens with [the design system](lib/core/ui/design_system.dart). Use `Spacing`, `Corners`, `ColorScheme` and `ChessColors.of(context)` instead of hard-coded values. Reuse `AppButton`, `AppTextField`, `AppDataTable`, `showConfirmDialog`, `showAppSnackBar`, `EmptyState`, `LoadingState` and the chess widgets. Review additions in Settings → Widget showcase in debug builds.
- Adapt layouts to screen size. Support touch as well as mouse and keyboard. Keep shortcuts, hover states and compact layouts for desktop.
- Guard desktop plugins with `isDesktop(defaultTargetPlatform)` from [platform.dart](lib/core/platform.dart) or use a mobile no-op like `WindowTitleService`.
- Use enums for statuses and results, including wins, draws and forfeits. A missing game result is `null`.
- Write short imperative commits such as `Add player list screen (#7)`. `ccp` means commit checkpoint.

## Testing

- Test domain logic independently of widgets. Use table-driven cases for rules and regression tests for bug fixes.
- Use an isolated SQLite database per persistence test. Override providers in widget tests as needed.
- Use deterministic clocks and seeds. Keep tests safe to run in parallel where practical and run them in GitHub Actions.
