import 'package:easy_data_table/easy_data_table.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'person.dart';

const _john = Person(name: 'John Doe', age: 25);

Future<void> _pump(WidgetTester tester, EasyColumn<Person> column) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: EasyDataTable<Person>(columns: [column], rows: const [_john]),
      ),
    ),
  );
}

void main() {
  testWidgets('sync text is visible on the first frame', (tester) async {
    await _pump(tester, EasyColumn(headerText: 'Name', cellText: (p, _) => p.name));
    expect(find.text('John Doe'), findsOneWidget);
  });

  testWidgets('async text appears once the future completes', (tester) async {
    await _pump(
      tester,
      EasyColumn(
        headerText: 'Name',
        cellText: (p, _) => Future.delayed(const Duration(milliseconds: 10), () => p.name),
      ),
    );
    expect(find.text('John Doe'), findsNothing);

    await tester.pump(const Duration(milliseconds: 10));
    expect(find.text('John Doe'), findsOneWidget);
  });

  testWidgets('async cells are not refetched when the parent rebuilds', (tester) async {
    var calls = 0;
    final column = EasyColumn<Person>(
      headerText: 'Name',
      cellText: (p, _) async {
        calls++;
        return p.name;
      },
    );

    await _pump(tester, column);
    await tester.pumpAndSettle();
    await _pump(tester, column);
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(find.text('John Doe'), findsOneWidget);
  });

  testWidgets('a failing future shows an error icon with the message', (tester) async {
    await _pump(tester, EasyColumn(headerText: 'Name', cellText: (p, _) => Future.error('boom')));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.byTooltip('boom'), findsOneWidget);
  });

  testWidgets('cellWidgetBuilder replaces the text and skips cellText', (tester) async {
    var textCalls = 0;
    await _pump(
      tester,
      EasyColumn(
        headerText: 'Name',
        cellText: (p, _) {
          textCalls++;
          return p.name;
        },
        cellWidgetBuilder: (p, _) => const Icon(Icons.person),
      ),
    );

    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(textCalls, 0);
  });
}
