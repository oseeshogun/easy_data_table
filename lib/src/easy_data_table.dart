import 'package:material_ui/material_ui.dart';

import 'easy_column.dart';
import 'utils.dart';
import 'widgets/easy_cell.dart';
import 'widgets/empty.dart';

/// A data table that only needs columns and rows.
///
/// ```dart
/// EasyDataTable<Person>(
///   columns: [
///     EasyColumn(headerText: 'Name', cellText: (p, i) => p.name, sortable: true),
///     EasyColumn(headerText: 'Age', cellText: (p, i) => '${p.age}', sortable: true),
///   ],
///   rows: people,
/// )
/// ```
///
/// Colors follow the app's [ColorScheme] unless you override them, so the
/// table works in light and dark mode out of the box.
class EasyDataTable<T> extends StatefulWidget {
  /// The columns of the table, in display order.
  final List<EasyColumn<T>> columns;

  /// The items shown in the table, one row per item.
  final List<T> rows;

  /// The default text alignment for headers and cells. Each column can
  /// override it with [EasyColumn.textAlign].
  final TextAlign textAlign;

  /// The color of the sort arrow in the header. Defaults to the header text
  /// color.
  final Color? headerIconColor;

  /// Whether to show a checkbox column when [onSelectChanged] is set.
  ///
  /// When `false`, tapping a row still calls [onSelectChanged].
  final bool showCheckboxColumn;

  /// The background color of the header row. Defaults to
  /// [ColorScheme.primary].
  final WidgetStateProperty<Color?>? headingRowColor;

  /// The text style of the header. Defaults to a color that contrasts with
  /// [headingRowColor].
  final TextStyle? headingTextStyle;

  /// Empty space around the table.
  final EdgeInsetsGeometry padding;

  /// Empty space around the table.
  @Deprecated('Use padding instead. This parameter was deprecated in 0.1.0.')
  final EdgeInsets? horizontalPadding;

  /// The background color of data rows. Defaults to
  /// [ColorScheme.surfaceContainerLow].
  ///
  /// Selected rows use [selectedRowColor] instead.
  final WidgetStateProperty<Color?>? dataRowColor;

  /// Called when the user selects or deselects a row, by tapping the row or
  /// its checkbox. When `null`, rows are not selectable.
  final void Function(bool? selected, T item)? onSelectChanged;

  /// The rows currently selected. Rows are matched with `==`, so give your
  /// model an `==` operator (for example with `equatable`) or pass the same
  /// instances that are in [rows].
  final List<T> selectedRows;

  /// The background color of selected rows. Defaults to
  /// [ColorScheme.primaryContainer].
  final Color? selectedRowColor;

  /// Builds the widget shown below the header when [rows] is empty.
  /// Defaults to [EasyDataTableEmptyWidget].
  final Widget Function(BuildContext context)? emptyItemBuilder;

  /// Creates a table from [columns] and [rows].
  const EasyDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.textAlign = TextAlign.center,
    this.headerIconColor,
    this.showCheckboxColumn = true,
    this.headingRowColor,
    this.headingTextStyle,
    this.padding = EdgeInsets.zero,
    @Deprecated('Use padding instead. This parameter was deprecated in 0.1.0.') this.horizontalPadding,
    this.dataRowColor,
    this.onSelectChanged,
    this.selectedRows = const [],
    this.selectedRowColor,
    this.emptyItemBuilder,
  });

  @override
  State<EasyDataTable<T>> createState() => _EasyDataTableState<T>();
}

class _EasyDataTableState<T> extends State<EasyDataTable<T>> {
  int? _currentSortColumn;
  bool _isAscending = true;

  @override
  void didUpdateWidget(covariant EasyDataTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sortColumn = _currentSortColumn;
    if (sortColumn != null && (sortColumn >= widget.columns.length || !widget.columns[sortColumn].sortable)) {
      _currentSortColumn = null;
      _isAscending = true;
    }
  }

  /// Returns the rows in display order. The sort is stable: rows that compare
  /// equal keep their original order.
  List<T> _sortedRows() {
    final sortColumn = _currentSortColumn;
    final rows = widget.rows;
    if (sortColumn == null) return List.of(rows);

    final column = widget.columns[sortColumn];
    final order = List.generate(rows.length, (i) => i)
      ..sort((a, b) {
        final result = column.compare(rows[a], a, rows[b], b, _isAscending);
        return result != 0 ? result : a.compareTo(b);
      });
    return [for (final i in order) rows[i]];
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() {
      _currentSortColumn = columnIndex;
      _isAscending = ascending;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final rows = _sortedRows();
    final selected = widget.selectedRows.toSet();
    final onSelectChanged = widget.onSelectChanged;

    final headingRowColor = widget.headingRowColor ?? WidgetStatePropertyAll(colors.primary);
    final headingTextStyle =
        widget.headingTextStyle ??
        TextStyle(
          color: widget.headingRowColor == null
              ? colors.onPrimary
              : calculateTextColor(headingRowColor.resolve(const {}) ?? colors.surface),
          fontWeight: FontWeight.w600,
        );

    final dataRowColor = WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.selected)) return widget.selectedRowColor ?? colors.primaryContainer;
      return (widget.dataRowColor ?? WidgetStatePropertyAll(colors.surfaceContainerLow)).resolve(states);
    });

    final dataTable = Theme(
      data: theme.copyWith(
        iconTheme: theme.iconTheme.copyWith(color: widget.headerIconColor ?? headingTextStyle.color),
      ),
      child: DataTable(
        showCheckboxColumn: widget.showCheckboxColumn,
        headingRowColor: headingRowColor,
        headingTextStyle: headingTextStyle,
        dataRowColor: dataRowColor,
        sortColumnIndex: _currentSortColumn,
        sortAscending: _isAscending,
        columns: [
          for (final column in widget.columns)
            DataColumn(
              mouseCursor: column.mouseCursor,
              tooltip: column.tooltip,
              label:
                  column.header ??
                  Expanded(child: Text(column.headerText, textAlign: column.textAlign ?? widget.textAlign)),
              onSort: column.sortable ? _onSort : null,
            ),
        ],
        rows: [
          for (final (index, row) in rows.indexed)
            DataRow(
              selected: selected.contains(row),
              onSelectChanged: onSelectChanged == null ? null : (value) => onSelectChanged(value, row),
              cells: [
                for (final column in widget.columns)
                  DataCell(
                    SizedBox(
                      width: column.width,
                      child: EasyCell<T>(
                        column: column,
                        row: row,
                        index: index,
                        textAlign: column.textAlign ?? widget.textAlign,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );

    // ignore: deprecated_member_use_from_same_package
    final padding = widget.horizontalPadding ?? widget.padding;

    return SingleChildScrollView(
      child: Column(
        children: [
          SingleChildScrollView(padding: padding, scrollDirection: Axis.horizontal, child: dataTable),
          if (rows.isEmpty) widget.emptyItemBuilder?.call(context) ?? const EasyDataTableEmptyWidget(),
        ],
      ),
    );
  }
}
