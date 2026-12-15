# Isolani

A chess tournament organization app for tournament organizers and arbiters.

## Product decisions

- **Flutter cross-platform app, desktop first**: Windows, macOS and Linux are the main platforms. Android and iOS (tablets and phones) are supported too, for example for result entry at the board: they must build and run, but screens are designed for desktop first (#44). Not web.
- **Offline-first.** The app must work fully without internet at the venue. The local SQLite database is the source of truth; sync with a backend comes later (milestone M4).
- **Back end deferred.** No server, accounts or rating calculations yet. Anything that needs a server goes behind an interface with a local or fake implementation.
- **Logic runs locally.** Pairing and tiebreaks run inside the app, behind replaceable interfaces (`PairingEngine`, etc.).
- **Sync-ready data from day one:** client-generated UUIDs (never auto-increment ids), `createdAt`/`updatedAt` in UTC, soft deletes (`deletedAt`) instead of hard deletes.
- **Public results website:** a possible later, separate project. Don't build web-specific features in this app.

## Stack

- Flutter stable. The SDK is at `C:\Users\sondr\dev\flutter` on the main dev machine.
- State management: Riverpod
- Routing: go_router
- Local database: drift (SQLite)
- Feature-first layout: `lib/features/<feature>/` for screens and logic, `lib/core/` for shared data, UI and routing code. Domain models live in `lib/core/models/` (freezed, mixing in `SyncEntity`).

Issue #1 confirms these choices; if it changes them, update this file.

## Commands

```sh
flutter pub get
flutter run -d windows        # or: macos, linux, an Android emulator or device, an iOS simulator
flutter analyze
flutter test
dart format .
dart run build_runner build   # after cloning and after changing drift/Riverpod/freezed code (generated files are not committed)
```

## Workflow: one issue per thread

The backlog is in GitHub issues on `IsolaniChess/isolani-test-1`, tracked on the project board
https://github.com/orgs/IsolaniChess/projects/1 (milestones M1 Foundation → M2 Core tournament flow → M3 Polish & sharing → M4 Sync & publishing).

When asked to "do #N":

1. Read the issue (`gh issue view N`), including its acceptance criteria and dependencies. If a dependency isn't done, say so before starting.
2. Move the card to **In progress** (see below) and assign the issue to `staidigital`.
3. Branch from an up-to-date `dev` (`git fetch` first, then branch from `origin/dev`): `<N>-<short-slug>`, e.g. `1-scaffold-flutter-app`.
4. Implement it and tick off the acceptance criteria. Add tests for logic (models, repositories, pairing, tiebreaks).
5. Run `flutter analyze`, `flutter test` and `dart format --set-exit-if-changed .`; all must pass. Commit, push the branch and report back. Stop there: don't open a PR until the user asks for one.
6. When the user asks, open a PR against `dev` with `Closes #N` in the body and a short list of what was done, plus anything left out. Then move the card to **In review**.
7. Don't merge; the user reviews and merges. Merging closes the issue and the board moves it to Done.

Out-of-scope ideas or follow-ups go into new issues (with an `area:` label, a `priority:` label and a milestone), not into the current PR.

### Branching

- `dev` is the default and integration branch. Every feature, fix and chore branch starts from `dev` and goes back into `dev` through a PR, never into `main`.
- One issue, one branch. Each issue gets its own branch, `<N>-<short-slug>`, used for that issue only: don't combine issues in one branch, and don't start an issue on another issue's branch. Small changes without an issue (docs, tooling) use `chore/<short-slug>`.
- A branch is finished when its PR is merged into `dev`. GitHub then deletes it on GitHub automatically; delete the local copy too. After a squash merge git doesn't see the branch as merged, so check the PR is merged (`gh pr view <branch> --json state`) and then use `git branch -D <branch>`. Don't keep working on a merged branch: follow-up work gets a new issue and a new branch.
- `main` is the release branch. It only takes PRs from `dev`, and only when the user decides to release. Don't open a `dev` → `main` PR unless the user asks for one. CI fails any PR into `main` that comes from another branch.
- A ruleset on `main` blocks the merge until all CI checks pass, including the macOS build. It allows merge commits only (no squash or rebase), so `dev` and `main` keep the same history.
- If a feature branch falls behind `dev` and conflicts, merge `origin/dev` into it. Don't rebase a branch that is already pushed.

### Moving a card on the board

```sh
# Find the item id of issue N on the board
ITEM=$(gh project item-list 1 --owner IsolaniChess --format json --limit 200 \
  --jq '.items[] | select(.content.number == N) | .id')

gh project item-edit --project-id PVT_kwDOBz8rOc4Bv1Zu --id "$ITEM" \
  --field-id PVTSSF_lADOBz8rOc4Bv1Zuzht0Ejw --single-select-option-id <OPTION>
```

| Status | Option id |
|---|---|
| Backlog | `2a52606d` |
| Ready | `a8596e28` |
| In progress | `8c2af430` |
| In review | `6ff27bfe` |
| Done | `2f1ce886` |

## Conventions

- Keep UI widgets free of data access; screens read and write through repository interfaces and providers.
- Build screens from the design system (`import 'core/ui/design_system.dart'`): `Spacing`/`Corners` instead of literal numbers, `AppButton`, `AppTextField`, `AppDataTable`, `showConfirmDialog`, `showAppSnackBar`, `EmptyState`/`LoadingState`, and the chess widgets. Colors come from the theme (`ColorScheme`, `ChessColors.of(context)`), never hard-coded. Review new widgets in the widget showcase (Settings → Widget showcase, debug builds).
- Use enums for statuses and results, never free strings. Results: `1-0`, `½-½`, `0-1`, forfeits, unplayed.
- Design for desktop: mouse and keyboard, hover states, keyboard shortcuts, compact density, resizable windows. Keep screens usable on a touch screen and a phone-sized window (the app shell switches to a bottom navigation bar below 600 px).
- Guard desktop-only plugins and APIs (such as `window_manager`) with `isDesktop(defaultTargetPlatform)` from `lib/core/platform.dart`, or put them behind an interface with a no-op implementation for mobile, like `WindowTitleService`.
- Commit messages: imperative and short, e.g. `Add player list screen (#7)`.
