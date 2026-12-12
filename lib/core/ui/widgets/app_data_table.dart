import 'package:material_ui/material_ui.dart';

import '../theme/spacing.dart';

/// A column of an [AppDataTable].
class AppTableColumn<T> {
  /// A column whose cells are built by `cell`.
  const AppTableColumn({
    required this.label,
    required Widget Function(T row) this._cell,
    this.width,
    this.flex = 1,
    this.numeric = false,
    this.compare,
    this.descendingFirst = false,
    this.tooltip,
  }) : _text = null;

  /// A column of plain text, cut off with an ellipsis when it does not fit.
  const AppTableColumn.text({
    required this.label,
    required String Function(T row) this._text,
    this.width,
    this.flex = 1,
    this.numeric = false,
    this.compare,
    this.descendingFirst = false,
    this.tooltip,
  }) : _cell = null;

  /// Header text.
  final String label;

  /// Fixed width in logical pixels. If null, the column shares the space left
  /// over with the other flexible columns, by [flex].
  final double? width;

  /// Share of the left-over space, for columns without a [width].
  final int flex;

  /// Whether the column holds numbers, such as ratings or points: they are
  /// right-aligned with digits of equal width, so they line up.
  final bool numeric;

  /// Orders two rows by this column. If set, clicking the header sorts by it.
  final Comparator<T>? compare;

  /// Whether the first click on the header sorts in descending order, such
  /// as highest rating first.
  final bool descendingFirst;

  /// Shown when hovering the header, such as the full name of an
  /// abbreviation.
  final String? tooltip;

  final Widget Function(T row)? _cell;
  final String Function(T row)? _text;

  bool get sortable => compare != null;

  Widget _buildCell(T row) {
    final cell = _cell;
    if (cell != null) return cell(row);
    return Text(
      _text!(row),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: numeric ? TextAlign.end : TextAlign.start,
    );
  }
}

/// A compact table for long lists such as players or pairings.
///
/// Builds only the rows on screen, so it stays fast with thousands of rows.
/// Rows highlight on hover; with [onRowTap] they can be clicked and reached
/// with the keyboard. Clicking a sortable column header sorts by it, in
/// ascending order unless the column is [AppTableColumn.descendingFirst];
/// clicking it again reverses the order.
///
/// By default the table fills the height it is given and scrolls; set
/// [shrinkWrap] to make it as tall as its rows, inside something that already
/// scrolls. If the columns do not fit the width, it scrolls sideways.
class AppDataTable<T> extends StatefulWidget {
  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowTap,
    this.isSelected,
    this.empty,
    this.initialSortColumn,
    this.initialSortAscending = true,
    this.rowHeight = 36,
    this.shrinkWrap = false,
  });

  final List<AppTableColumn<T>> columns;
  final List<T> rows;

  /// Called when a row is clicked, or activated with Enter or Space.
  final ValueChanged<T>? onRowTap;

  /// Whether a row is shown as selected.
  final bool Function(T row)? isSelected;

  /// Shown below the header when there are no rows.
  final Widget? empty;

  /// Index of the column to sort by at first, or null to keep [rows] order.
  final int? initialSortColumn;
  final bool initialSortAscending;

  final double rowHeight;

  /// Whether the table is as tall as its rows instead of filling its parent.
  final bool shrinkWrap;

  @override
  State<AppDataTable<T>> createState() => _AppDataTableState<T>();
}

class _AppDataTableState<T> extends State<AppDataTable<T>> {
  static const _cellPadding = EdgeInsets.symmetric(horizontal: Spacing.m);
  static const _minFlexWidth = 80.0;

  int? _sortColumn;
  late bool _ascending;
  late List<T> _sorted;

  @override
  void initState() {
    super.initState();
    _sortColumn = widget.initialSortColumn;
    _ascending = widget.initialSortAscending;
    _sort();
  }

  @override
  void didUpdateWidget(AppDataTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.rows, widget.rows) ||
        !identical(oldWidget.columns, widget.columns)) {
      final column = _sortColumn;
      if (column != null && column >= widget.columns.length) {
        _sortColumn = null;
      }
      _sort();
    }
  }

  void _sort() {
    final column = _sortColumn;
    final compare = column == null ? null : widget.columns[column].compare;
    if (compare == null) {
      _sorted = widget.rows;
      return;
    }
    // List.sort is not stable; sort by index on ties to keep the given order.
    final indexed = widget.rows.indexed.toList()
      ..sort((a, b) {
        final c = _ascending ? compare(a.$2, b.$2) : compare(b.$2, a.$2);
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    _sorted = [for (final (_, row) in indexed) row];
  }

  void _onHeaderTap(int column) {
    setState(() {
      if (_sortColumn == column) {
        _ascending = !_ascending;
      } else {
        _sortColumn = column;
        _ascending = !widget.columns[column].descendingFirst;
      }
      _sort();
    });
  }

  double get _minWidth {
    var width = 0.0;
    for (final column in widget.columns) {
      width += column.width ?? _minFlexWidth;
    }
    return width;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final minWidth = _minWidth;
        final table = _buildTable(context);
        if (!constraints.hasBoundedWidth || constraints.maxWidth >= minWidth) {
          return table;
        }
        return Scrollbar(
          notificationPredicate: (n) => n.depth == 0,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: minWidth, child: table),
          ),
        );
      },
    );
  }

  Widget _buildTable(BuildContext context) {
    final theme = Theme.of(context);
    final header = _Header<T>(
      columns: widget.columns,
      sortColumn: _sortColumn,
      ascending: _ascending,
      onTap: _onHeaderTap,
      cellPadding: _cellPadding,
    );

    final Widget body;
    if (_sorted.isEmpty) {
      final empty = Padding(
        padding: const EdgeInsets.all(Spacing.l),
        child:
            widget.empty ??
            Text(
              'Nothing to show',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      );
      body = widget.shrinkWrap ? empty : Expanded(child: empty);
    } else {
      final list = ListView.builder(
        shrinkWrap: widget.shrinkWrap,
        physics: widget.shrinkWrap
            ? const NeverScrollableScrollPhysics()
            : null,
        itemExtent: widget.rowHeight,
        itemCount: _sorted.length,
        itemBuilder: (context, index) {
          final row = _sorted[index];
          final onRowTap = widget.onRowTap;
          return _Row<T>(
            row: row,
            columns: widget.columns,
            cellPadding: _cellPadding,
            selected: widget.isSelected?.call(row) ?? false,
            onTap: onRowTap == null ? null : () => onRowTap(row),
          );
        },
      );
      body = widget.shrinkWrap ? list : Expanded(child: list);
    }

    return Column(
      mainAxisSize: widget.shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [header, body],
    );
  }
}

/// Lays out one cell per column: fixed widths first, the rest by flex.
List<Widget> _cells<T>(
  List<AppTableColumn<T>> columns,
  EdgeInsetsGeometry padding,
  Widget Function(int index, AppTableColumn<T> column) build,
) => [
  for (final (index, column) in columns.indexed)
    if (column.width case final width?)
      SizedBox(
        width: width,
        child: Padding(padding: padding, child: build(index, column)),
      )
    else
      Expanded(
        flex: column.flex,
        child: Padding(padding: padding, child: build(index, column)),
      ),
];

class _Header<T> extends StatelessWidget {
  const _Header({
    required this.columns,
    required this.sortColumn,
    required this.ascending,
    required this.onTap,
    required this.cellPadding,
  });

  final List<AppTableColumn<T>> columns;
  final int? sortColumn;
  final bool ascending;
  final ValueChanged<int> onTap;
  final EdgeInsetsGeometry cellPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Material(
      color: theme.colorScheme.surfaceContainer,
      shape: Border(
        bottom: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: SizedBox(
        height: 40,
        child: Row(
          children: _cells(columns, EdgeInsets.zero, (index, column) {
            final sorted = sortColumn == index;
            final label = Row(
              mainAxisAlignment: column.numeric
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    column.label,
                    style: style,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (sorted) ...[
                  const SizedBox(width: Spacing.xs),
                  Icon(
                    ascending ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 16,
                    color: style?.color,
                  ),
                ],
              ],
            );

            Widget cell = Padding(padding: cellPadding, child: label);
            if (column.sortable) {
              cell = Semantics(
                button: true,
                child: InkWell(
                  onTap: () => onTap(index),
                  child: SizedBox.expand(
                    child: Align(
                      alignment: column.numeric
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: cell,
                    ),
                  ),
                ),
              );
            } else {
              cell = Align(
                alignment: column.numeric
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: cell,
              );
            }
            final tooltip =
                column.tooltip ??
                (column.sortable ? 'Sort by ${column.label}' : null);
            return tooltip == null
                ? cell
                : Tooltip(message: tooltip, child: cell);
          }),
        ),
      ),
    );
  }
}

class _Row<T> extends StatefulWidget {
  const _Row({
    required this.row,
    required this.columns,
    required this.cellPadding,
    required this.selected,
    required this.onTap,
  });

  final T row;
  final List<AppTableColumn<T>> columns;
  final EdgeInsetsGeometry cellPadding;
  final bool selected;
  final VoidCallback? onTap;

  @override
  State<_Row<T>> createState() => _RowState<T>();
}

class _RowState<T> extends State<_Row<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final Color? background;
    if (widget.selected) {
      background = scheme.secondaryContainer;
    } else if (_hovered) {
      background = scheme.onSurface.withValues(alpha: 0.05);
    } else {
      background = null;
    }

    final content = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.bodyMedium?.copyWith(
          color: widget.selected
              ? scheme.onSecondaryContainer
              : scheme.onSurface,
        ),
        child: Row(
          children: _cells(widget.columns, widget.cellPadding, (_, column) {
            final cell = column._buildCell(widget.row);
            return Align(
              alignment: column.numeric
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: column.numeric
                  ? DefaultTextStyle.merge(
                      style: const TextStyle(
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                      child: cell,
                    )
                  : cell,
            );
          }),
        ),
      ),
    );

    final onTap = widget.onTap;
    // A Material per row, so click splashes show on top of the background.
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: background ?? Colors.transparent,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                // The row paints its own hover color.
                hoverColor: Colors.transparent,
                child: content,
              ),
      ),
    );
  }
}
