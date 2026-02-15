import 'package:drift/drift.dart';
import 'tagsdata.dart';

class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  IntColumn get categoryId => integer().nullable().references(Tags, #id,)();
}