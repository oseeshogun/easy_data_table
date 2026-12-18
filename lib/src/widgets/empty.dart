import 'package:material_ui/material_ui.dart';

/// The default widget shown by an empty `EasyDataTable`.
class EasyDataTableEmptyWidget extends StatelessWidget {
  /// Creates the empty-state widget with an optional [message].
  const EasyDataTableEmptyWidget({super.key, this.message = 'No data available'});

  /// The text shown next to the info icon.
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, size: 20, color: colors.primary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              message,
              style: TextStyle(fontWeight: FontWeight.bold, color: colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
