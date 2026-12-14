import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/data.dart';
import '../../core/models/models.dart';
import '../../core/ui/app_shortcuts.dart';
import '../../core/ui/design_system.dart';
import 'player_filter.dart';
import 'player_form_dialog.dart';
import 'players_providers.dart';

/// The player database: every player, with a name search, federation and
/// club filters, and sorting by clicking the column headers. Clicking a
/// player (or Enter on it) opens it for editing.
///
/// Ctrl/Cmd+F focuses the search and Ctrl/Cmd+N adds a player.
class PlayersScreen extends ConsumerStatefulWidget {
  const PlayersScreen({super.key});

  @override
  ConsumerState<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends ConsumerState<PlayersScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode(debugLabel: 'Player search');
  var _filter = PlayerFilter.none;

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _addPlayer() => _openForm();

  Future<void> _openForm([Player? player]) async {
    final result = await showPlayerFormDialog(context, player: player);
    if (result == null || !mounted) return;
    final name = result.player.displayName;
    switch (result.action) {
      case PlayerFormAction.created:
        showAppSnackBar(context, 'Added $name', kind: SnackBarKind.success);
      case PlayerFormAction.updated:
        showAppSnackBar(context, 'Saved $name', kind: SnackBarKind.success);
      case PlayerFormAction.deleted:
        final repository = ref.read(playerRepositoryProvider);
        showAppSnackBar(
          context,
          'Deleted $name',
          kind: SnackBarKind.success,
          actionLabel: 'Undo',
          // Saving the player as it was before the delete brings it back.
          onAction: () => repository.save(result.player),
        );
    }
  }

  void _focusSearch() {
    _searchFocus.requestFocus();
    _search.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _search.text.length,
    );
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _filter = _filter.withSearch(''));
  }

  void _clearFilters() {
    _search.clear();
    setState(() => _filter = PlayerFilter.none);
  }

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(playersProvider);
    final hasPlayers = players.value?.isNotEmpty ?? false;
    final addShortcut = shortcutLabel(newItemShortcut(defaultTargetPlatform));

    return Actions(
      actions: {
        NewItemIntent: CallbackAction<NewItemIntent>(
          onInvoke: (_) {
            _addPlayer();
            return null;
          },
        ),
        // Without players there is nothing to search: leave Ctrl+F to the
        // shell, which says so.
        if (hasPlayers)
          SearchIntent: CallbackAction<SearchIntent>(
            onInvoke: (_) {
              _focusSearch();
              return null;
            },
          ),
      },
      // Keeps focus inside the page, so its shortcuts reach the actions above
      // before nothing else is focused.
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Players'),
            actions: [
              AppButton(
                label: 'Add player',
                icon: Icons.person_add_alt_1_outlined,
                tooltip: 'Add player ($addShortcut)',
                onPressed: _addPlayer,
              ),
              const SizedBox(width: Spacing.l),
            ],
          ),
          body: AsyncValueView(
            value: players,
            loadingMessage: 'Loading players…',
            onRetry: () => ref.invalidate(playersProvider),
            data: (players) => players.isEmpty
                ? EmptyState(
                    icon: Icons.people_outline,
                    title: 'No players yet',
                    message:
                        'Players you add are kept here and can be '
                        'registered to any tournament.',
                    actions: [
                      AppButton(
                        label: 'Add player',
                        icon: Icons.person_add_alt_1_outlined,
                        onPressed: _addPlayer,
                      ),
                    ],
                  )
                : _buildList(context, players),
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<Player> players) {
    final shown = _filter.apply(players);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(Spacing.l),
          child: _buildToolbar(context, players, shown.length),
        ),
        Expanded(
          child: AppDataTable<Player>(
            columns: _columns,
            rows: shown,
            onRowTap: _openForm,
            initialSortColumn: 0,
            empty: EmptyState(
              icon: Icons.search_off,
              title: 'No players match',
              message: 'Try another name, or clear the search and filters.',
              actions: [
                AppButton.outlined(
                  label: 'Clear filters',
                  icon: Icons.filter_alt_off_outlined,
                  onPressed: _clearFilters,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToolbar(
    BuildContext context,
    List<Player> players,
    int shownCount,
  ) {
    final theme = Theme.of(context);
    final federation = _filter.federation;
    final club = _filter.club;
    // Keep the selected value an option even if its last player is gone, so
    // the dropdown can still show it.
    final federations = federationsOf(players);
    if (federation != null && !federations.contains(federation)) {
      federations.add(federation);
    }
    final clubs = clubsOf(players);
    if (club != null && !clubs.contains(club)) clubs.add(club);

    final total = players.length;
    final count = shownCount == total
        ? _playerCount(total)
        : '$shownCount of ${_playerCount(total)}';

    return Wrap(
      spacing: Spacing.m,
      runSpacing: Spacing.m,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 280,
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): _clearSearch,
            },
            child: AppTextField(
              label: 'Search by name',
              controller: _search,
              focusNode: _searchFocus,
              prefixIcon: Icons.search,
              textInputAction: TextInputAction.search,
              suffix: _filter.search.isEmpty
                  ? null
                  : _ClearButton(onPressed: _clearSearch),
              onChanged: (text) =>
                  setState(() => _filter = _filter.withSearch(text)),
            ),
          ),
        ),
        if (federations.isNotEmpty)
          SizedBox(
            width: 180,
            child: AppDropdown<String>(
              label: 'Federation',
              options: federations,
              optionLabel: (f) => f,
              value: federation,
              noneLabel: 'All federations',
              onChanged: (f) =>
                  setState(() => _filter = _filter.withFederation(f)),
            ),
          ),
        if (clubs.isNotEmpty)
          SizedBox(
            width: 240,
            child: AppDropdown<String>(
              label: 'Club',
              options: clubs,
              optionLabel: (c) => c,
              value: club,
              noneLabel: 'All clubs',
              onChanged: (c) => setState(() => _filter = _filter.withClub(c)),
            ),
          ),
        if (_filter.isActive)
          AppButton.text(
            label: 'Clear filters',
            icon: Icons.filter_alt_off_outlined,
            onPressed: _clearFilters,
          ),
        Text(
          count,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  static String _playerCount(int n) => n == 1 ? '1 player' : '$n players';

  static final _columns = <AppTableColumn<Player>>[
    AppTableColumn.text(
      label: 'Name',
      flex: 3,
      text: (p) => p.displayName,
      compare: comparePlayersByName,
    ),
    AppTableColumn(
      label: 'Title',
      width: 72,
      cell: (p) => switch (p.title) {
        final title? => TitleBadge(title: title),
        null => const SizedBox.shrink(),
      },
      compare: (a, b) =>
          compareNullsLast(a.title, b.title, (x, y) => x.index - y.index),
    ),
    AppTableColumn.text(
      label: 'Rating',
      width: 88,
      numeric: true,
      text: (p) => p.rating?.toString() ?? '–',
      compare: comparePlayersByRating,
      descendingFirst: true,
    ),
    AppTableColumn.text(
      label: 'Fed',
      tooltip: 'Federation',
      width: 72,
      text: (p) => p.federation ?? '',
      compare: (a, b) =>
          compareNullsLast(a.federation, b.federation, compareIgnoringCase),
    ),
    AppTableColumn.text(
      label: 'Club',
      flex: 2,
      text: (p) => p.club ?? '',
      compare: (a, b) => compareNullsLast(a.club, b.club, compareIgnoringCase),
    ),
  ];
}

/// Clears the search field.
class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Clear search (Esc)',
      icon: const Icon(Icons.close),
      iconSize: 18,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
      onPressed: onPressed,
    );
  }
}
