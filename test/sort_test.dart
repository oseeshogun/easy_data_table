import 'package:easy_data_table/easy_data_table.dart';
import 'package:easy_data_table/src/easy_column.dart' show compareCellValues;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'person.dart';

const _people = [Person(name: 'bob', age: 9), Person(name: 'Alice', age: 30), Person(name: 'Carl', age: 100)];

List<String> _namesInTable(WidgetTester tester) {
  final table = tester.widget<DataTable>(find.byType(DataTable));
  return [
    for (final row in table.rows)
      tester.widget<Text>(find.descendant(of: find.byWidget(row.cells.first.child), matching: find.byType(Text))).data!,
  ];
}

Future<void> _pump(WidgetTester tester, List<EasyColumn<Person>> columns) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: EasyDataTable<Person>(columns: columns, rows: _people),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('compareCellValues', () {
    test('compares numbers numerically', () {
      expect(compareCellValues('9', '100'), lessThan(0));
      expect(compareCellValues('2.5', '-1'), greaterThan(0));
    });

    test('compares text case-insensitively', () {
      expect(compareCellValues('bob', 'Alice'), greaterThan(0));
      expect(compareCellValues('alice', 'Bob'), lessThan(0));
    });

    test('puts empty values last', () {
      expect(compareCellValues('', 'a'), greaterThan(0));
      expect(compareCellValues(null, 'a'), greaterThan(0));
      expect(compareCellValues(null, ''), 0);
    });
  });

  testWidgets('default sort uses the column value, not the row toString', (tester) async {
    await _pump(tester, [
      EasyColumn(headerText: 'Name', cellText: (p, _) => p.name),
      EasyColumn(headerText: 'Age', cellText: (p, _) => '${p.age}', sortable: true),
    ]);

    await tester.tap(find.text('Age'));
    await tester.pumpAndSettle();
    expect(_namesInTable(tester), ['bob', 'Alice', 'Carl']);

    await tester.tap(find.text('Age'));
    await tester.pumpAndSettle();
    expect(_namesInTable(tester), ['Carl', 'Alice', 'bob']);
  });

  testWidgets('custom sort function is used', (tester) async {
    await _pump(tester, [
      EasyColumn(
        headerText: 'Name',
        cellText: (p, _) => p.name,
        sortable: true,
        sort: (a, b, ascending) => ascending ? a.name.length.compareTo(b.name.length) : 0,
      ),
    ]);

    await tester.tap(find.text('Name'));
    await tester.pumpAndSettle();
    expect(_namesInTable(tester), ['bob', 'Carl', 'Alice']);
  });

  testWidgets('removing the sorted column resets sorting instead of crashing', (tester) async {
    final name = EasyColumn<Person>(headerText: 'Name', cellText: (p, _) => p.name);
    await _pump(tester, [name, EasyColumn(headerText: 'Age', cellText: (p, _) => '${p.age}', sortable: true)]);

    await tester.tap(find.text('Age'));
    await tester.pumpAndSettle();

    await _pump(tester, [name]);
    expect(tester.takeException(), isNull);
    expect(_namesInTable(tester), ['bob', 'Alice', 'Carl']);
  });
}
