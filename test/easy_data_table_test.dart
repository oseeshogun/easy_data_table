import 'package:easy_data_table/easy_data_table.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'person.dart';

const _people = [Person(name: 'John Doe', age: 25), Person(name: 'Jane Doe', age: 30)];

final _columns = [
  EasyColumn<Person>(headerText: 'Name', cellText: (item, index) => item.name),
  EasyColumn<Person>(headerText: 'Age', cellText: (item, index) => item.age.toString()),
];

Future<void> _pumpTable(WidgetTester tester, EasyDataTable<Person> table) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: table)));
  await tester.pumpAndSettle();
}

DataTable _dataTable(WidgetTester tester) => tester.widget<DataTable>(find.byType(DataTable));

void main() {
  testWidgets('renders headers, rows and cells', (tester) async {
    await _pumpTable(tester, EasyDataTable<Person>(columns: _columns, rows: _people));

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Age'), findsOneWidget);
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);

    final table = _dataTable(tester);
    expect(table.rows, hasLength(2));
    expect(table.rows.every((row) => row.cells.length == 2), isTrue);
  });

  testWidgets('tapping a row checkbox calls onSelectChanged', (tester) async {
    final selected = <Person>[];

    await _pumpTable(
      tester,
      EasyDataTable<Person>(
        columns: _columns,
        rows: _people,
        onSelectChanged: (value, person) {
          if (value ?? false) selected.add(person);
        },
      ),
    );

    // The first checkbox is the "select all" box in the heading row.
    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pump();

    expect(selected, [_people.first]);
  });

  testWidgets('shows the default empty widget when there are no rows', (tester) async {
    await _pumpTable(tester, EasyDataTable<Person>(columns: _columns, rows: const []));

    expect(find.byType(EasyDataTableEmptyWidget), findsOneWidget);
  });

  testWidgets('uses emptyItemBuilder when provided', (tester) async {
    await _pumpTable(
      tester,
      EasyDataTable<Person>(columns: _columns, rows: const [], emptyItemBuilder: (_) => const Text('Nothing here')),
    );

    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.byType(EasyDataTableEmptyWidget), findsNothing);
  });
}
