## 0.1.0

See [MIGRATION.md](MIGRATION.md) for upgrade steps. `dart fix --apply` handles the renames.

**Breaking**

* Requires Dart `^3.13.0` and Flutter `>=3.47.0`.
* Built on `package:material_ui` instead of the deprecated `package:flutter/material.dart`.
* Default colors now come from the app's `ColorScheme`.
* Checkboxes only appear when `onSelectChanged` is set. Row taps call it even with `showCheckboxColumn: false`.
* `EasyColumn.sort` returns `null` when no custom sort function is given.

**Fixes**

* The default sort compares the column's value (numbers numerically, text case-insensitively) instead of `row.toString()`.
* `dataRowColor` was ignored. It is now applied.
* Removing the sorted column no longer throws a `RangeError`.
* Cells are no longer blank for one frame, and async cells are not refetched on every rebuild.
* Failing async cells show an error icon instead of an empty cell.
* Tests work again.

**Features**

* `rowsPerPage` for optional pagination.
* `EasyColumn.header` and `EasyDataTable.padding` (replace the deprecated `headerBuilder` and `horizontalPadding`).
* `EasyDataTableEmptyWidget(message: ...)`.
* Stable sorting and dark mode support.

**Chores**

* Removed the unused `tuple` dependency.
* Upgraded `flutter_lints` to 6 and documented every public API.
* Added `dart fix` data (`lib/fix_data.yaml`) with golden tests.

## 0.0.2

* Update Readme

## 0.0.1

* Initial Release
