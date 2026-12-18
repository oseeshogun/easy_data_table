import 'package:material_ui/material_ui.dart';

/// Returns black or white, whichever reads better on [background].
Color calculateTextColor(Color background) {
  return ThemeData.estimateBrightnessForColor(background) == Brightness.light ? Colors.black : Colors.white;
}
