import 'package:easy_data_table/easy_data_table.dart';
import 'package:material_ui/material_ui.dart';

class Item {
  const Item(this.name);
  final String name;
}

void main() {
  final column = EasyColumn<Item>(
    headerText: 'Name',
    headerBuilder: const Text('Name'),
    cellText: (item, index) => item.name,
  );
  column.headerBuilder;

  final table = EasyDataTable<Item>(
    columns: [column],
    rows: const [],
    horizontalPadding: const EdgeInsets.symmetric(horizontal: 16),
  );
  table.horizontalPadding;
}
