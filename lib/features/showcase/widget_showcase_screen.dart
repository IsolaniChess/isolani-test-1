import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/ui/design_system.dart';

/// Every shared widget and the theme in one page, to review how they look
/// and behave in light and dark mode. Reached from Settings in debug builds.
class WidgetShowcaseScreen extends StatefulWidget {
  const WidgetShowcaseScreen({super.key});

  @override
  State<WidgetShowcaseScreen> createState() => _WidgetShowcaseScreenState();
}

class _WidgetShowcaseScreenState extends State<WidgetShowcaseScreen> {
  /// Brightness to preview in, or null to follow the app (the OS setting).
  Brightness? _brightness;

  @override
  Widget build(BuildContext context) {
    final brightness = _brightness;
    final content = Builder(
      builder: (context) => ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: const _ShowcaseBody(),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Widget showcase'),
        actions: [
          SegmentedButton<Brightness?>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: null,
                label: Text('System'),
                icon: Icon(Icons.brightness_auto_outlined),
              ),
              ButtonSegment(
                value: Brightness.light,
                label: Text('Light'),
                icon: Icon(Icons.light_mode_outlined),
              ),
              ButtonSegment(
                value: Brightness.dark,
                label: Text('Dark'),
                icon: Icon(Icons.dark_mode_outlined),
              ),
            ],
            selected: {brightness},
            onSelectionChanged: (selection) =>
                setState(() => _brightness = selection.first),
          ),
          const SizedBox(width: Spacing.l),
        ],
      ),
      body: brightness == null
          ? content
          : Theme(data: buildAppTheme(brightness), child: content),
    );
  }
}

class _ShowcaseBody extends StatelessWidget {
  const _ShowcaseBody();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(Spacing.xl),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Spacing.l,
              children: [
                _ColorsSection(),
                _TypographySection(),
                _ButtonsSection(),
                _InputsSection(),
                _ChessSection(),
                _TableSection(),
                _FeedbackSection(),
                _StatesSection(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorsSection extends StatelessWidget {
  const _ColorsSection();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chess = ChessColors.of(context);

    return SectionCard(
      title: 'Colors',
      subtitle: 'Material 3 scheme from the seed color, plus chess colors',
      child: Wrap(
        spacing: Spacing.s,
        runSpacing: Spacing.s,
        children: [
          _Swatch('primary', scheme.primary, scheme.onPrimary),
          _Swatch(
            'primaryContainer',
            scheme.primaryContainer,
            scheme.onPrimaryContainer,
          ),
          _Swatch('secondary', scheme.secondary, scheme.onSecondary),
          _Swatch(
            'secondaryContainer',
            scheme.secondaryContainer,
            scheme.onSecondaryContainer,
          ),
          _Swatch(
            'tertiaryContainer',
            scheme.tertiaryContainer,
            scheme.onTertiaryContainer,
          ),
          _Swatch('error', scheme.error, scheme.onError),
          _Swatch('surface', scheme.surface, scheme.onSurface),
          _Swatch(
            'surfaceContainer',
            scheme.surfaceContainer,
            scheme.onSurface,
          ),
          _Swatch('win', chess.win, chess.onWin),
          _Swatch('draw', chess.draw, chess.onDraw),
          _Swatch('loss', chess.loss, chess.onLoss),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.name, this.color, this.onColor);

  final String name;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      height: 56,
      padding: const EdgeInsets.all(Spacing.s),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(Corners.medium),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      alignment: Alignment.bottomLeft,
      child: Text(
        name,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: onColor),
      ),
    );
  }
}

class _TypographySection extends StatelessWidget {
  const _TypographySection();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final styles = {
      'headlineSmall': text.headlineSmall,
      'titleLarge': text.titleLarge,
      'titleMedium': text.titleMedium,
      'titleSmall': text.titleSmall,
      'bodyLarge': text.bodyLarge,
      'bodyMedium': text.bodyMedium,
      'bodySmall': text.bodySmall,
      'labelLarge': text.labelLarge,
      'labelSmall': text.labelSmall,
    };

    return SectionCard(
      title: 'Typography',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Spacing.xs,
        children: [
          for (final MapEntry(:key, :value) in styles.entries)
            Text('$key · Round 5: Berg – Hansen ½-½', style: value),
        ],
      ),
    );
  }
}

class _ButtonsSection extends StatelessWidget {
  const _ButtonsSection();

  @override
  Widget build(BuildContext context) {
    void pressed() => showAppSnackBar(context, 'Button pressed');

    return SectionCard(
      title: 'Buttons',
      subtitle: 'Hover for tooltips. Busy buttons cannot be pressed.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Spacing.m,
        children: [
          Wrap(
            spacing: Spacing.s,
            runSpacing: Spacing.s,
            children: [
              AppButton(
                label: 'Start round',
                icon: Icons.play_arrow,
                tooltip: 'Pair and start the next round',
                onPressed: pressed,
              ),
              AppButton.tonal(label: 'Tonal', onPressed: pressed),
              AppButton.outlined(
                label: 'Export',
                icon: Icons.download_outlined,
                onPressed: pressed,
              ),
              AppButton.text(label: 'Cancel', onPressed: pressed),
              AppButton.destructive(
                label: 'Delete',
                icon: Icons.delete_outline,
                onPressed: pressed,
              ),
            ],
          ),
          const Wrap(
            spacing: Spacing.s,
            runSpacing: Spacing.s,
            children: [
              AppButton(label: 'Disabled', onPressed: null),
              AppButton(label: 'Saving', busy: true, onPressed: null),
              AppButton.outlined(
                label: 'Pairing',
                icon: Icons.shuffle,
                busy: true,
                onPressed: null,
              ),
            ],
          ),
          Wrap(
            spacing: Spacing.s,
            children: [
              IconButton(
                tooltip: 'Edit',
                onPressed: pressed,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton.filledTonal(
                tooltip: 'Add player',
                onPressed: pressed,
                icon: const Icon(Icons.person_add_alt),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InputsSection extends StatefulWidget {
  const _InputsSection();

  @override
  State<_InputsSection> createState() => _InputsSectionState();
}

class _InputsSectionState extends State<_InputsSection> {
  ChessTitle? _title = ChessTitle.fideMaster;
  String _federation = 'NOR';

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Text fields and dropdowns',
      child: Form(
        child: Column(
          spacing: Spacing.l,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.m,
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Last name',
                    isRequired: true,
                    hint: 'Hansen',
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a last name'
                        : null,
                  ),
                ),
                const Expanded(
                  child: AppTextField(
                    label: 'Rating',
                    prefixIcon: Icons.trending_up,
                    helperText: 'Leave empty if unrated',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.m,
              children: [
                Expanded(
                  child: AppDropdown<ChessTitle>(
                    label: 'Title',
                    options: ChessTitle.values,
                    optionLabel: TitleBadge.fullName,
                    noneLabel: 'No title',
                    value: _title,
                    onChanged: (title) => setState(() => _title = title),
                  ),
                ),
                Expanded(
                  child: AppDropdown<String>(
                    label: 'Federation',
                    options: const ['NOR', 'SWE', 'DEN', 'FIN', 'ISL'],
                    optionLabel: (code) => code,
                    value: _federation,
                    onChanged: (code) =>
                        setState(() => _federation = code ?? _federation),
                  ),
                ),
                const Expanded(
                  child: AppTextField(
                    label: 'FIDE id',
                    initialValue: '1234567',
                    enabled: false,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChessSection extends StatelessWidget {
  const _ChessSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget label(String text) => SizedBox(
      width: 160,
      child: Text(text, style: theme.textTheme.labelLarge),
    );

    return SectionCard(
      title: 'Chess widgets',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Spacing.m,
        children: [
          Row(
            children: [
              label('Results'),
              Expanded(
                child: Wrap(
                  spacing: Spacing.s,
                  runSpacing: Spacing.s,
                  children: [
                    for (final result in GameResult.values)
                      ResultChip(result: result),
                    const ResultChip(result: null),
                  ],
                ),
              ),
            ],
          ),
          Row(
            children: [
              label('For white'),
              Expanded(
                child: Wrap(
                  spacing: Spacing.s,
                  runSpacing: Spacing.s,
                  children: [
                    for (final result in GameResult.values)
                      ResultChip(result: result, perspective: PieceColor.white),
                  ],
                ),
              ),
            ],
          ),
          Row(
            children: [
              label('Clickable'),
              ResultChip(
                result: null,
                onPressed: () => showAppSnackBar(context, 'Enter result…'),
              ),
            ],
          ),
          Row(
            children: [
              label('Piece colors'),
              const Wrap(
                spacing: Spacing.l,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  PieceColorIndicator(color: PieceColor.white),
                  PieceColorIndicator(color: PieceColor.black),
                  PieceColorIndicator(color: PieceColor.white, showLabel: true),
                  PieceColorIndicator(color: PieceColor.black, showLabel: true),
                ],
              ),
            ],
          ),
          Row(
            children: [
              label('Titles'),
              Expanded(
                child: Wrap(
                  spacing: Spacing.s,
                  runSpacing: Spacing.s,
                  children: [
                    for (final title in ChessTitle.values)
                      TitleBadge(title: title),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

typedef _SamplePlayer = ({
  int seed,
  String name,
  ChessTitle? title,
  int? rating,
  String federation,
  double points,
});

const _samplePlayers = <_SamplePlayer>[
  (
    seed: 1,
    name: 'Hansen, Ida',
    title: ChessTitle.womanFideMaster,
    rating: 2215,
    federation: 'NOR',
    points: 3.5,
  ),
  (
    seed: 2,
    name: 'Berg, Ola',
    title: ChessTitle.fideMaster,
    rating: 2304,
    federation: 'NOR',
    points: 3,
  ),
  (
    seed: 3,
    name: 'Lindqvist, Erik',
    title: null,
    rating: 1987,
    federation: 'SWE',
    points: 2.5,
  ),
  (
    seed: 4,
    name: 'Nielsen, Freja',
    title: null,
    rating: null,
    federation: 'DEN',
    points: 2.5,
  ),
  (
    seed: 5,
    name: 'Virtanen, Aleksi',
    title: ChessTitle.internationalMaster,
    rating: 2421,
    federation: 'FIN',
    points: 4,
  ),
];

class _TableSection extends StatefulWidget {
  const _TableSection();

  @override
  State<_TableSection> createState() => _TableSectionState();
}

class _TableSectionState extends State<_TableSection> {
  int? _selected;
  bool _empty = false;

  static final _columns = <AppTableColumn<_SamplePlayer>>[
    AppTableColumn.text(
      label: '#',
      tooltip: 'Starting rank',
      width: 56,
      numeric: true,
      text: (p) => '${p.seed}',
      compare: (a, b) => a.seed.compareTo(b.seed),
    ),
    AppTableColumn(
      label: 'Name',
      flex: 3,
      cell: (p) => Row(
        spacing: Spacing.s,
        children: [
          if (p.title case final title?) TitleBadge(title: title),
          Flexible(child: Text(p.name, overflow: TextOverflow.ellipsis)),
        ],
      ),
      compare: (a, b) => a.name.compareTo(b.name),
    ),
    AppTableColumn.text(
      label: 'Fed',
      tooltip: 'Federation',
      width: 72,
      text: (p) => p.federation,
      compare: (a, b) => a.federation.compareTo(b.federation),
    ),
    AppTableColumn.text(
      label: 'Rating',
      width: 88,
      numeric: true,
      text: (p) => p.rating?.toString() ?? '–',
      compare: (a, b) => (a.rating ?? 0).compareTo(b.rating ?? 0),
    ),
    AppTableColumn.text(
      label: 'Pts',
      tooltip: 'Points',
      width: 72,
      numeric: true,
      text: (p) => _formatPoints(p.points),
      compare: (a, b) => a.points.compareTo(b.points),
    ),
  ];

  static String _formatPoints(double points) {
    final whole = points.truncate();
    final half = points - whole >= 0.5;
    if (!half) return '$whole';
    return whole == 0 ? '½' : '$whole½';
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Data table',
      subtitle: 'Click a header to sort, a row to select it',
      padding: EdgeInsets.zero,
      actions: [
        FilterChip(
          label: const Text('Empty'),
          selected: _empty,
          onSelected: (value) => setState(() => _empty = value),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.only(top: Spacing.m),
        child: AppDataTable<_SamplePlayer>(
          shrinkWrap: true,
          columns: _columns,
          rows: _empty ? const [] : _samplePlayers,
          isSelected: (p) => p.seed == _selected,
          onRowTap: (p) => setState(() => _selected = p.seed),
          empty: const EmptyState(
            icon: Icons.people_outline,
            title: 'No players yet',
            message: 'Players you register will be listed here.',
          ),
        ),
      ),
    );
  }
}

class _FeedbackSection extends StatelessWidget {
  const _FeedbackSection();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Snackbars and dialogs',
      child: Wrap(
        spacing: Spacing.s,
        runSpacing: Spacing.s,
        children: [
          AppButton.outlined(
            label: 'Info',
            onPressed: () => showAppSnackBar(context, 'Round 3 paired'),
          ),
          AppButton.outlined(
            label: 'Success',
            onPressed: () => showAppSnackBar(
              context,
              'Result saved',
              kind: SnackBarKind.success,
            ),
          ),
          AppButton.outlined(
            label: 'Error',
            onPressed: () => showAppSnackBar(
              context,
              'Could not save the result',
              kind: SnackBarKind.error,
            ),
          ),
          AppButton.outlined(
            label: 'With action',
            onPressed: () => showAppSnackBar(
              context,
              'Player removed',
              actionLabel: 'Undo',
              onAction: () {},
            ),
          ),
          AppButton.outlined(
            label: 'Confirm dialog',
            onPressed: () => _confirm(context, destructive: false),
          ),
          AppButton.outlined(
            label: 'Destructive dialog',
            onPressed: () => _confirm(context, destructive: true),
          ),
        ],
      ),
    );
  }

  Future<void> _confirm(
    BuildContext context, {
    required bool destructive,
  }) async {
    final confirmed = await showConfirmDialog(
      context,
      title: destructive ? 'Delete tournament?' : 'Start round 4?',
      message: destructive
          ? 'This removes the tournament and all its rounds.'
          : 'Pairings can no longer be changed once the round has started.',
      confirmLabel: destructive ? 'Delete' : 'Start round',
      destructive: destructive,
    );
    if (!context.mounted) return;
    showAppSnackBar(context, confirmed ? 'Confirmed' : 'Cancelled');
  }
}

class _StatesSection extends StatelessWidget {
  const _StatesSection();

  @override
  Widget build(BuildContext context) {
    Widget box(Widget child) => Expanded(
      child: SizedBox(height: 240, child: Card.outlined(child: child)),
    );

    return SectionCard(
      title: 'Empty, loading and error states',
      child: Row(
        spacing: Spacing.m,
        children: [
          box(
            EmptyState(
              icon: Icons.emoji_events_outlined,
              title: 'No tournaments yet',
              message: 'Create a tournament to get started.',
              actions: [
                AppButton(
                  label: 'New tournament',
                  icon: Icons.add,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          box(const LoadingState(message: 'Loading players…')),
          box(
            ErrorState(
              error: 'The database file could not be opened.',
              onRetry: () {},
            ),
          ),
        ],
      ),
    );
  }
}
