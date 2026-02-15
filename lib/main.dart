import 'package:flutter/material.dart';
import 'package:lesson_29/data/database.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final AppDatabase database = AppDatabase();
  final TextEditingController _titleController = TextEditingController();

    @override
    void dispose() {
      _titleController.dispose();
      database.close();
      super.dispose();
    }

  Future<void> _addTodo() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      return;
    }
    debugPrint('➕ Adding task: $title');
    await database.insertTask(TasksCompanion.insert(title: title));
    debugPrint('✅ Task added successfully');
    _titleController.clear();
  }

  Future<void> _deleteAllTasks() async {
    debugPrint('🗑️ Deleting all tasks');
    await database.deleteAllTasks();
    debugPrint('✅ All tasks deleted');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'New todo',
                        ),
                        onSubmitted: (_) => _addTodo(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _addTodo,
                      child: const Text('Add'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: _deleteAllTasks                  ,
                      child: const Text('Delete all'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: StreamBuilder<List<Task>>(
                    stream: database.watchAllTasks(),
                    builder: (context, snapshot) {
                      final todos = snapshot.data ?? const [];
                      return ListView.builder(
                        itemCount: todos.length,
                        itemBuilder: (context, index) {
                          final todo = todos[index];
                          return ListTile(
                            title: Text("${todo.id}: ${todo.title}"),
                            trailing: Checkbox(
                              value: todo.completed,
                              onChanged: (value) {
                                debugPrint('🔄 Updating task ${todo.id}: completed = $value');
                                database.updateTaskCompletion(todo.id, value ?? false);
                              },
                            ),
                            onLongPress: () {
                              debugPrint('🗑️ Long press on task ${todo.id}');
                              database.deleteTask(todo.id);
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
