/// A simple and efficient way to use data tables in Flutter.
///
/// Describe your columns with [EasyColumn], hand your rows to
/// [EasyDataTable], and get sorting, selection and pagination for free.
library;

import 'src/easy_column.dart';
import 'src/easy_data_table.dart';

export 'src/easy_column.dart' hide compareCellValues;
export 'src/easy_data_table.dart';
export 'src/widgets/empty.dart';
