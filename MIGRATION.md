# Migration guide

## 0.0.x → 0.1.0

Most apps only need three steps:

```bash
flutter upgrade                    # Flutter 3.47 or newer
flutter pub add easy_data_table:^0.1.0 material_ui
dart fix --apply                   # renames deprecated easy_data_table APIs
```

Then read [Behaviour changes](#behaviour-changes) to check nothing surprises you.

### 1. New requirements

| | 0.0.x | 0.1.0 |
|---|---|---|
| Dart | `>=3.1.1` | `^3.13.0` |
| Flutter | `>=1.17.0` (incorrect) | `>=3.47.0` |
| Material library | `package:flutter/material.dart` | `package:material_ui/material_ui.dart` |
| `tuple` dependency | pulled in (unused) | removed |

#### Use `material_ui` in your app too

Flutter 3.47 deprecated `package:flutter/material.dart` in favour of the
[`material_ui`](https://pub.dev/packages/material_ui) package, and
easy_data_table now builds on `material_ui`.

The two libraries are **separate copies**. If your app still builds its
`MaterialApp`/`Theme` with `flutter/material.dart`, the table cannot see that
theme and falls back to default colors. Switch your imports:

```dart
// Before
import 'package:flutter/material.dart';

// After
import 'package:material_ui/material_ui.dart';
```

If you cannot migrate yet, stay on `easy_data_table: ^0.0.2`.

If your app imported `package:tuple` without declaring it, add it to your own
`pubspec.yaml`, since easy_data_table no longer brings it in.

### 2. Renamed APIs (automatic with `dart fix`)

The old names still work in 0.1.0 but are deprecated and will be removed in
the next major version. `dart fix --apply` rewrites them for you.

| Before | After | Notes |
|---|---|---|
| `EasyColumn(headerBuilder: ...)` | `EasyColumn(header: ...)` | It was always a `Widget`, not a builder. |
| `column.headerBuilder` | `column.header` | |
| `EasyDataTable(horizontalPadding: ...)` | `EasyDataTable(padding: ...)` | It always padded every side. Now accepts any `EdgeInsetsGeometry`. |
| `table.horizontalPadding` | `table.padding` | |

```dart
// Before
EasyDataTable<Person>(
  horizontalPadding: const EdgeInsets.symmetric(horizontal: 16),
  columns: [
    EasyColumn(headerText: 'Name', headerBuilder: const Icon(Icons.person), cellText: (p, i) => p.name),
  ],
  rows: people,
)

// After
EasyDataTable<Person>(
  padding: const EdgeInsets.symmetric(horizontal: 16),
  columns: [
    EasyColumn(headerText: 'Name', header: const Icon(Icons.person), cellText: (p, i) => p.name),
  ],
  rows: people,
)
```

### 3. Behaviour changes

#### Sorting

- **The default sort now uses the column's value.** Before, every sortable
  column without a `sort` function compared `row.toString()`, so all columns
  sorted the same unrelated way. Now rows are compared by `cellText`:
  numbers numerically (`9 < 100`), text case-insensitively, and empty values
  last. Sorting is also stable.
- `EasyColumn.sort` now returns `null` when you did not pass a custom
  function (it used to return the default function). To compare two rows the
  way the table does, call `column.compare(a, indexA, b, indexB, ascending)`.
- Async `cellText` cannot be sorted by default. Give those columns a `sort`
  function (debug builds assert if you don't).

#### Selection

- **Checkboxes only appear when `onSelectChanged` is set.** Before, they
  appeared (and did nothing) even without a handler.
- **Tapping a row calls `onSelectChanged` even with `showCheckboxColumn: false`.**
  If you hid the checkbox column to turn selection off, remove
  `onSelectChanged` instead.
- Rows in `selectedRows` are highlighted even when the checkbox column is
  hidden.

#### Colors

Defaults now come from your app's `ColorScheme`, so the table follows light
and dark mode:

| Property | 0.0.x default | 0.1.0 default |
|---|---|---|
| `headingRowColor` | `Theme.primaryColor` | `colorScheme.primary` |
| header text | black/white by brightness | `colorScheme.onPrimary` |
| `dataRowColor` | `Color.fromRGBO(241, 240, 240, 1)` | `colorScheme.surfaceContainerLow` |
| `selectedRowColor` | `Color(0xFF419EE0)` at 30% | `colorScheme.primaryContainer` |

**`dataRowColor` now works.** In 0.0.x it was silently ignored, because each
row set its own color. If you passed one, it is now applied, and it may look
different from before.

To keep the old look:

```dart
EasyDataTable<Person>(
  headingRowColor: WidgetStatePropertyAll(Theme.of(context).primaryColor),
  dataRowColor: const WidgetStatePropertyAll(Color.fromRGBO(241, 240, 240, 1)),
  selectedRowColor: const Color.fromARGB(255, 65, 158, 224).withValues(alpha: 0.3),
  // ...
)
```

#### Cells

- Synchronous `cellText` is shown on the first frame. Before, every cell was
  blank for one frame.
- A `Future` from `cellText`/`cellWidgetBuilder` is reused when the parent
  rebuilds with the same row, instead of being called again on every build.
- A failing `Future` shows an error icon whose tooltip is the error message,
  instead of an empty cell.
- `cellText` is no longer called for columns that use `cellWidgetBuilder`.
- Text is limited to one line with an ellipsis for every `textAlign`. Before,
  only centered text was limited.

### 4. New features you may want

```dart
EasyDataTable<Person>(
  columns: columns,
  rows: people,
  rowsPerPage: 10, // optional pagination, null shows every row
  emptyItemBuilder: (_) => const EasyDataTableEmptyWidget(message: 'No people yet'),
)
```

With `rowsPerPage`, the `index` passed to `cellText` is the row's absolute
position in the sorted list, not its position on the page.
