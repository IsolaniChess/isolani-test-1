# Navigation on desktop and mobile

Status: implemented. Routes can lead to placeholder screens.

## Shell and routes

[AppShell](../lib/core/ui/app_shell.dart) wraps the pages registered in
[the router](../lib/core/routing/app_router.dart). Dashboard, Tournaments, Players and
Settings share the same destinations across screen sizes. Below 600 logical
pixels wide, a bottom bar replaces the sidebar and omits the sync indicator.
The sidebar uses icons from 600 to 999 and expands at 1000. Native window
titles apply only on desktop.

Tournament detail and round routes sit under Tournaments. Unknown paths
show a missing-page screen. On narrow screens it links home and omits
the bottom bar.

Use [AppRoutes](../lib/core/routing/app_routes.dart) to build locations.
`AppRoutes.round(id, 3)` opens round three. Invalid round numbers open
the missing-page screen.

## Shortcuts

See the [shortcut table](../README.md#navigation-and-shortcuts).
Pages can handle `NewItemIntent` and `SearchIntent` through Flutter `Actions`.
The [Players screen](../lib/features/players/players_screen.dart) shows how
to focus search and open the add-player form. The shell supplies a fallback when a page has no handler.
