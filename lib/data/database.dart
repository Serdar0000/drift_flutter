import "package:drift/drift.dart";
import "package:drift_flutter/drift_flutter.dart";
import 'package:flutter/foundation.dart';
import 'tasks.dart';
import 'tagsdata.dart';

part "database.g.dart"; 

@DriftDatabase(tables: [Tasks, Tags])
class AppDatabase extends _$AppDatabase {
  AppDatabase(): super(_openConnection());

  @override
  int get schemaVersion => 1;
  
  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: "app.db",
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }
  
  // Database methods
  Future<int> insertTask(TasksCompanion entry) async {
    if (kDebugMode) debugPrint('📝 Inserting task into database');
    return into(tasks).insert(entry);
  }
  
  Future<List<Task>> getAllTasks() => select(tasks).get();
  
  Stream<List<Task>> watchAllTasks() => select(tasks).watch();
  
  Future<void> deleteAllTasks() async {
    if (kDebugMode) debugPrint('🗑️ Deleting all tasks from database');
    await delete(tasks).go();
  }
  
  Future<int> deleteTask(int id) async {
    if (kDebugMode) debugPrint('🗑️ Deleting task $id from database');
    return (delete(tasks)..where((t) => t.id.equals(id))).go();
  }
  
  Future<void> updateTaskCompletion(int id, bool completed) async {
    if (kDebugMode) debugPrint('🔄 Updating task $id completion to $completed');
    await (update(tasks)..where((t) => t.id.equals(id)))
        .write(TasksCompanion(completed: Value(completed)));
  }
}