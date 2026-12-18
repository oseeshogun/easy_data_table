import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Compares two rows for sorting.
///
/// [ascending] tells which direction the user picked, so the function can
/// return `a.compareTo(b)` when it is `true` and `b.compareTo(a)` otherwise.
typedef EasySortFunction<T> = int Function(T a, T b, bool ascending);

/// Describes one column of an [EasyDataTable].
///
/// Only [headerText] and [cellText] are required:
///
/// ```dart
/// EasyColumn<Person>(
///   headerText: 'Name',
///   cellText: (person, index) => person.name,
///   sortable: true,
/// )
/// ```
class EasyColumn<T> {
  /// The text shown in the column header.
  final String headerText;

  /// A custom widget for the header. When `null`, [headerText] is used.
  ///
  /// Typically, this will be a [Text] widget. It could also be an
  /// [Icon] (typically using size 18), or a [Row] with an icon and
  /// some text.
  ///
  /// The widget is placed within a [Row] along with the sort indicator
  /// (if applicable). Wrap its content in an [Expanded] or [Flexible] to
  /// control how it flexes, otherwise an exception occurs when the
  /// available space is insufficient.
  ///
  /// The widget should not include the sort indicator.
  final Widget? header;

  /// A custom widget for the header.
  @Deprecated('Use header instead. This parameter was deprecated in 0.1.0.')
  Widget? get headerBuilder => header;

  /// Returns the text shown in this column's cell for [item].
  ///
  /// [index] is the position of the row in the table, after sorting.
  /// The function may return a [Future]; the cell stays empty until it
  /// completes.
  final FutureOr<String?> Function(T item, int index) cellText;

  /// Returns a custom widget for this column's cell. When `null`,
  /// [cellText] is shown as text.
  ///
  /// Like [cellText], it may return a [Future].
  final FutureOr<Widget?> Function(T item, int index)? cellWidgetBuilder;

  /// Whether tapping the header sorts the table by this column.
  final bool sortable;

  /// How the text is aligned in this column. Defaults to
  /// [EasyDataTable.textAlign].
  final TextAlign? textAlign;

  /// The fixed width of the column. When `null`, the column sizes itself to
  /// its content.
  final double? width;

  /// The column heading's tooltip.
  ///
  /// This is a longer description of the column heading, for cases
  /// where the heading might have been abbreviated to keep the column
  /// width to a reasonable size.
  final String? tooltip;

  /// The cursor for a mouse pointer when it enters or is hovering over the
  /// heading row.
  ///
  /// [WidgetStateProperty.resolve] is used for the following [WidgetState]s:
  ///
  ///  * [WidgetState.disabled].
  ///
  /// If this is null, then the value of [DataTableThemeData.headingCellCursor]
  /// is used. If that's null, then [WidgetStateMouseCursor.clickable] is used.
  final WidgetStateProperty<MouseCursor?>? mouseCursor;

  /// Creates a column.
  ///
  /// When [sortable] is `true` and no [sort] function is given, rows are
  /// sorted by the value returned by [cellText]: numerically when both
  /// values are numbers, alphabetically (case-insensitive) otherwise.
  const EasyColumn({
    required this.headerText,
    Widget? header,
    @Deprecated('Use header instead. This parameter was deprecated in 0.1.0.') Widget? headerBuilder,
    required this.cellText,
    this.cellWidgetBuilder,
    this.sortable = false,
    this.textAlign,
    this.width,
    this.tooltip,
    this.mouseCursor,
    this.sort,
  }) : header = header ?? headerBuilder;

  /// A custom sort function. When `null`, rows are compared by [cellText].
  final EasySortFunction<T>? sort;

  /// Compares [a] and [b] for this column.
  ///
  /// [indexA] and [indexB] are the rows' positions in [EasyDataTable.rows],
  /// passed to [cellText] by the default comparison.
  int compare(T a, int indexA, T b, int indexB, bool ascending) {
    final custom = sort;
    if (custom != null) return custom(a, b, ascending);

    final result = compareCellValues(cellText(a, indexA), cellText(b, indexB));
    return ascending ? result : -result;
  }
}

/// Compares two cell values the way the default column sort does.
///
/// Numbers are compared numerically, other text case-insensitively, and
/// empty values go last. Asynchronous values cannot be compared and are
/// treated as equal; give the column a `sort` function instead.
@visibleForTesting
int compareCellValues(FutureOr<String?> a, FutureOr<String?> b) {
  assert(
    a is! Future && b is! Future,
    'EasyColumn: cannot sort by an asynchronous cellText. Provide a `sort` function.',
  );
  final textA = a is String ? a.trim() : '';
  final textB = b is String ? b.trim() : '';

  if (textA.isEmpty || textB.isEmpty) {
    return (textA.isEmpty ? 1 : 0) - (textB.isEmpty ? 1 : 0);
  }

  final numA = num.tryParse(textA);
  final numB = num.tryParse(textB);
  if (numA != null && numB != null) return numA.compareTo(numB);

  final result = textA.toLowerCase().compareTo(textB.toLowerCase());
  return result != 0 ? result : textA.compareTo(textB);
}
