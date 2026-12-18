import 'package:easy_data_table/easy_data_table.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'person.dart';

const _people = [Person(name: 'John Doe', age: 25), Person(name: 'Jane Doe', age: 30)];

final _columns = [EasyColumn<Person>(headerText: 'Name', cellText: (p, _) => p.name)];

Future<void> _pump(WidgetTester tester, EasyDataTable<Person> table, {ThemeData? theme}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(body: table),
    ),
  );
  await tester.pumpAndSettle();
}

DataTable _table(WidgetTester tester) => tester.widget<DataTable>(find.byType(DataTable));

void main() {
  testWidgets('no checkboxes when onSelectChanged is null', (tester) async {
    await _pump(tester, EasyDataTable<Person>(columns: _columns, rows: _people));
    expect(find.byType(Checkbox), findsNothing);
  });

  testWidgets('tapping a row selects it even without the checkbox column', (tester) async {
    Person? tapped;
    await _pump(
      tester,
      EasyDataTable<Person>(
        columns: _columns,
        rows: _people,
        showCheckboxColumn: false,
        onSelectChanged: (_, person) => tapped = person,
      ),
    );

    expect(find.byType(Checkbox), findsNothing);
    await tester.tap(find.text('Jane Doe'));
    expect(tapped, _people.last);
  });

  testWidgets('selectedRows marks rows as selected (matched with ==)', (tester) async {
    await _pump(
      tester,
      EasyDataTable<Person>(
        columns: _columns,
        rows: _people,
        selectedRows: const [Person(name: 'Jane Doe', age: 30)],
        onSelectChanged: (_, _) {},
      ),
    );

    expect(_table(tester).rows.map((r) => r.selected), [false, true]);
  });

  testWidgets('dataRowColor and selectedRowColor are applied', (tester) async {
    const rowColor = Color(0xFF00FF00);
    const selectedColor = Color(0xFFFF0000);
    await _pump(
      tester,
      EasyDataTable<Person>(
        columns: _columns,
        rows: _people,
        dataRowColor: const WidgetStatePropertyAll(rowColor),
        selectedRowColor: selectedColor,
        selectedRows: [_people.first],
      ),
    );

    final color = _table(tester).dataRowColor!;
    expect(color.resolve({}), rowColor);
    expect(color.resolve({WidgetState.selected}), selectedColor);
  });

  testWidgets('default colors come from the color scheme in dark mode', (tester) async {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark),
    );
    await _pump(
      tester,
      EasyDataTable<Person>(columns: _columns, rows: _people),
      theme: theme,
    );

    final table = _table(tester);
    expect(table.headingRowColor!.resolve({}), theme.colorScheme.primary);
    expect(table.headingTextStyle!.color, theme.colorScheme.onPrimary);
    expect(table.dataRowColor!.resolve({}), theme.colorScheme.surfaceContainerLow);
  });

  testWidgets('deprecated headerBuilder and horizontalPadding still work', (tester) async {
    await _pump(
      tester,
      EasyDataTable<Person>(
        columns: [
          // ignore: deprecated_member_use_from_same_package
          EasyColumn(headerText: 'Name', headerBuilder: const Text('Custom'), cellText: (p, _) => p.name),
        ],
        rows: _people,
        // ignore: deprecated_member_use_from_same_package
        horizontalPadding: const EdgeInsets.all(12),
      ),
    );

    expect(find.text('Custom'), findsOneWidget);
    final scroll = tester.widget<SingleChildScrollView>(
      find.byWidgetPredicate((w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal),
    );
    expect(scroll.padding, const EdgeInsets.all(12));
  });
}
