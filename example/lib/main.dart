import 'package:easy_data_table/easy_data_table.dart';
import 'package:example/person.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Easy DataTable Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: const MyHomePage(title: 'Easy DataTable'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<Person> selected = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(
          selected.isEmpty ? widget.title : '${selected.length} selected',
        ),
      ),
      body: EasyDataTable<Person>(
        rows: persons,
        rowsPerPage: 10,
        padding: const EdgeInsets.all(16),
        selectedRows: selected,
        onSelectChanged: (value, person) {
          setState(
            () =>
                value == true ? selected.add(person) : selected.remove(person),
          );
        },
        columns: [
          // Sorted alphabetically by its text.
          EasyColumn(
            headerText: 'Name',
            cellText: (person, i) => person.name,
            sortable: true,
          ),
          // Numbers are sorted numerically, no custom sort needed.
          EasyColumn(
            headerText: 'Age',
            cellText: (person, i) => '${person.age}',
            sortable: true,
          ),
          // A custom widget instead of text.
          EasyColumn(
            headerText: 'Married',
            cellText: (person, i) => person.isMarried ? 'Yes' : 'No',
            cellWidgetBuilder: (person, i) =>
                Icon(person.isMarried ? Icons.favorite : Icons.favorite_border),
          ),
          EasyColumn(
            headerText: 'Height',
            cellText: (person, i) => '${person.height.toStringAsFixed(2)} m',
            sortable: true,
            sort: (a, b, ascending) => ascending
                ? a.height.compareTo(b.height)
                : b.height.compareTo(a.height),
          ),
          // Values can also be loaded asynchronously.
          EasyColumn(
            headerText: 'City',
            cellText: (person, i) => Future.delayed(
              const Duration(milliseconds: 300),
              () => person.city,
            ),
            textAlign: TextAlign.start,
          ),
        ],
      ),
    );
  }
}
