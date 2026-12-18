# Easy Data Table

[![pub package](https://img.shields.io/pub/v/easy_data_table?label=pub.dev&labelColor=333940&logo=dart)](https://pub.dev/packages/easy_data_table)

`easy_data_table` is a simple and efficient way to use data tables in Flutter.
Describe your columns, give it your rows, done.

<img src="https://raw.githubusercontent.com/oseeshogun/easy_data_table/main/example/example.png" alt="Image Demo" height="400"/>

## Features

- **Simple**: typed columns, one line each.
- **Sorting**: tap a header to sort. Numbers and text sort correctly with no extra code.
- **Selection**: checkboxes or row taps, with your own list of selected rows.
- **Pagination**: set `rowsPerPage` and you're done.
- **Async cells**: `cellText` can return a `Future`.
- **Themed**: uses your app's `ColorScheme`, so light and dark mode work out of the box.

## Get started

```bash
flutter pub add easy_data_table material_ui
```

```dart
import 'package:easy_data_table/easy_data_table.dart';
import 'package:material_ui/material_ui.dart';
```

> Requires Flutter 3.47 or newer. easy_data_table is built on
> [`material_ui`](https://pub.dev/packages/material_ui), which replaces the
> deprecated `package:flutter/material.dart`. Use `material_ui` in your app
> too, so the table picks up your theme.

## Usage

```dart
EasyDataTable<Person>(
  columns: [
    EasyColumn(headerText: 'Name', cellText: (person, index) => person.name, sortable: true),
    EasyColumn(headerText: 'Age', cellText: (person, index) => '${person.age}', sortable: true),
  ],
  rows: people,
)
```

### Selection

```dart
EasyDataTable<Person>(
  columns: columns,
  rows: people,
  selectedRows: selected,
  onSelectChanged: (isSelected, person) {
    setState(() => isSelected == true ? selected.add(person) : selected.remove(person));
  },
)
```

Rows are matched with `==`, so give your model an `==` (for example with
[`equatable`](https://pub.dev/packages/equatable)) or keep the same instances.
Set `showCheckboxColumn: false` to select by tapping rows, without checkboxes.

### Pagination

```dart
EasyDataTable<Person>(columns: columns, rows: people, rowsPerPage: 10)
```

### Custom cells and sorting

```dart
EasyColumn<Person>(
  headerText: 'Married',
  cellText: (person, index) => person.isMarried ? 'Yes' : 'No',
  // Show a widget instead of text.
  cellWidgetBuilder: (person, index) => Icon(person.isMarried ? Icons.favorite : Icons.favorite_border),
),
EasyColumn<Person>(
  headerText: 'Height',
  cellText: (person, index) => '${person.height} m',
  sortable: true,
  // Custom sort, when sorting by the text isn't what you want.
  sort: (a, b, ascending) => ascending ? a.height.compareTo(b.height) : b.height.compareTo(a.height),
),
EasyColumn<Person>(
  headerText: 'City',
  // Async values are fine. The cell fills in when the future completes.
  cellText: (person, index) => api.fetchCity(person.id),
),
```

### Customization

| Parameter | What it does |
|---|---|
| `textAlign` / `EasyColumn.textAlign` | Text alignment for the whole table or one column |
| `EasyColumn.width` | Fixed column width |
| `EasyColumn.header` | Custom header widget |
| `EasyColumn.tooltip` | Header tooltip |
| `headingRowColor`, `headingTextStyle`, `headerIconColor` | Header look |
| `dataRowColor`, `selectedRowColor` | Row colors |
| `padding` | Space around the table |
| `emptyItemBuilder` | What to show when there are no rows |

## Upgrading from 0.0.x

Run `dart fix --apply` to rename deprecated APIs automatically, then read the
[migration guide](MIGRATION.md) for the behaviour changes.

## Support and Contact

- Email: [omasuaku@gmail.com](mailto:omasuaku@gmail.com)
- Github: [oseeshogun](https://github.com/oseeshogun)

## Contribute

Any suggestion to improve/add is welcome, if you want to make a PR, you are welcome :)

```bash
flutter test                                   # unit and widget tests
flutter analyze
dart fix --compare-to-golden test_fixes        # dart fix migration tests
```
