import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../easy_column.dart';

/// Renders one cell of an [EasyColumn].
///
/// Synchronous values are built directly. A [Future] is only wrapped in a
/// [FutureBuilder] when the column actually returns one, and is reused
/// across rebuilds as long as the row and its position stay the same.
class EasyCell<T> extends StatefulWidget {
  /// Creates a cell for [row] in [column].
  const EasyCell({super.key, required this.column, required this.row, required this.index, required this.textAlign});

  /// The column this cell belongs to.
  final EasyColumn<T> column;

  /// The row item shown in this cell.
  final T row;

  /// The row position passed to [EasyColumn.cellText].
  final int index;

  /// The resolved text alignment for this cell.
  final TextAlign textAlign;

  @override
  State<EasyCell<T>> createState() => _EasyCellState<T>();
}

class _EasyCellState<T> extends State<EasyCell<T>> {
  Object? _value;
  Future<Object?>? _future;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant EasyCell<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sameCell =
        widget.row == oldWidget.row &&
        widget.index == oldWidget.index &&
        widget.column.headerText == oldWidget.column.headerText;
    // Sync values are cheap and always refreshed; a pending or completed
    // future is kept so that rebuilding the parent does not refetch it.
    if (_future == null || !sameCell) _resolve();
  }

  void _resolve() {
    final column = widget.column;
    final builder = column.cellWidgetBuilder;
    final FutureOr<Object?> value = builder != null
        ? builder(widget.row, widget.index)
        : column.cellText(widget.row, widget.index);

    if (value is Future<Object?>) {
      _future = value;
    } else {
      _future = null;
      _value = value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final future = _future;
    if (future == null) return _buildValue(context, _value);

    return FutureBuilder<Object?>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasError) return _EasyCellError(error: snapshot.error!);
        return _buildValue(context, snapshot.data);
      },
    );
  }

  Widget _buildValue(BuildContext context, Object? value) {
    if (value is Widget) return value;
    final text = value?.toString() ?? '';
    return Align(
      alignment: _alignmentFor(widget.textAlign, Directionality.of(context)),
      widthFactor: 1,
      child: Text(text, textAlign: widget.textAlign, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

AlignmentGeometry _alignmentFor(TextAlign align, TextDirection direction) {
  return switch (align) {
    TextAlign.center || TextAlign.justify => Alignment.center,
    TextAlign.left => Alignment.centerLeft,
    TextAlign.right => Alignment.centerRight,
    TextAlign.start => AlignmentDirectional.centerStart,
    TextAlign.end => AlignmentDirectional.centerEnd,
  };
}

class _EasyCellError extends StatelessWidget {
  const _EasyCellError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: error.toString(),
      child: Icon(Icons.error_outline, size: 18, color: Theme.of(context).colorScheme.error),
    );
  }
}
