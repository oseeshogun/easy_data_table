import 'package:easy_data_table/easy_data_table.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'person.dart';

final _people = [for (var i = 1; i <= 25; i++) Person(name: 'Person $i', age: i)];

Future<void> _pump(WidgetTester tester, List<Person> rows, {int? rowsPerPage = 10}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: EasyDataTable<Person>(
          columns: [
            EasyColumn(headerText: 'Name', cellText: (p, _) => p.name),
            EasyColumn(headerText: 'Age', cellText: (p, _) => '${p.age}', sortable: true),
            EasyColumn(headerText: '#', cellText: (_, i) => 'row $i'),
          ],
          rows: rows,
          rowsPerPage: rowsPerPage,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

int _rowCount(WidgetTester tester) => tester.widget<DataTable>(find.byType(DataTable)).rows.length;

void main() {
  testWidgets('shows every row and no controls by default', (tester) async {
    await _pump(tester, _people, rowsPerPage: null);
    expect(_rowCount(tester), 25);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('pages through the rows', (tester) async {
    await _pump(tester, _people);
    expect(_rowCount(tester), 10);
    expect(find.text('1–10 of 25'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('Person 11'), findsOneWidget);
    expect(find.text('row 10'), findsOneWidget, reason: 'index is the absolute row position');

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(_rowCount(tester), 5);
    expect(find.text('21–25 of 25'), findsOneWidget);

    final next = tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.chevron_right));
    expect(next.onPressed, isNull);
  });

  testWidgets('sorting applies to all rows and goes back to the first page', (tester) async {
    await _pump(tester, _people);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Age'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Age'));
    await tester.pumpAndSettle();

    expect(find.text('1–10 of 25'), findsOneWidget);
    expect(find.text('Person 25'), findsOneWidget);
  });

  testWidgets('clamps the page when rows shrink', (tester) async {
    await _pump(tester, _people);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();

    await _pump(tester, _people.take(4).toList());
    expect(_rowCount(tester), 4);
    expect(find.text('1–4 of 4'), findsOneWidget);
  });
}
