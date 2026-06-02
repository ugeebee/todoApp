import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'models/todo.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Minimal To-Do',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: Colors.white,
        fontFamily: 'RobotoMono', // Optional: Use a monospace font
      ),
      home: const TaskScreen(),
    );
  }
}

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final ApiService apiService = ApiService();
  List<Todo> allTodos = [];
  List<Todo> filteredTodos = [];
  String searchQuery = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final todos = await apiService.fetchTodos();
      setState(() {
        allTodos = todos;
        _runFilter(searchQuery);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _runFilter(String enteredKeyword) {
    List<Todo> results = [];
    if (enteredKeyword.isEmpty) {
      results = allTodos;
    } else {
      results = allTodos
          .where((task) =>
              task.title.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    }
    setState(() {
      searchQuery = enteredKeyword;
      filteredTodos = results;
    });
  }

  Future<void> _toggleComplete(Todo todo) async {
    todo.iscompleted = !todo.iscompleted;
    setState(() {}); // Optimistic UI update
    try {
      await apiService.saveTodo(todo);
    } catch (e) {
      todo.iscompleted = !todo.iscompleted; // Revert on failure
      setState(() {});
    }
  }

  Future<void> _deleteTask(String uuid) async {
    try {
      await apiService.deleteTodo(uuid);
      setState(() {
        allTodos.removeWhere((item) => item.uuid == uuid);
        _runFilter(searchQuery);
      });
    } catch (e) {
      // Handle error visually here if needed
    }
  }

  void _showTaskModal(BuildContext context, [Todo? existingTodo]) {
  // If editing, pre-fill the text fields with the existing data
  final titleController = TextEditingController(text: existingTodo?.title ?? '');
  final descController = TextEditingController(text: existingTodo?.description ?? '');

  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF1E1E1E),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Task Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descController,
              decoration: const InputDecoration(hintText: 'Description (Optional)'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              onPressed: () async {
                if (titleController.text.isNotEmpty) {
                  // Create or Update the task
                  final taskToSave = Todo(
                    // Reuse existing UUID if editing, otherwise generate a new one
                    uuid: existingTodo?.uuid ?? const Uuid().v4(),
                    title: titleController.text,
                    description: descController.text,
                    // Preserve the completion status if editing
                    iscompleted: existingTodo?.iscompleted ?? false,
                  );
                  
                  await apiService.saveTodo(taskToSave);
                  _loadData(); // Refresh the list
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: Text(existingTodo == null ? 'Save Task' : 'Update Task'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: _runFilter,
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : filteredTodos.isEmpty
                    ? const Center(child: Text('No tasks found.'))
                    : ListView.builder(
                        itemCount: filteredTodos.length,
                        itemBuilder: (context, index) {
                          final todo = filteredTodos[index];
                          return Dismissible(
                            key: Key(todo.uuid),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: Colors.red.shade800,
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (_) => _deleteTask(todo.uuid),
                            child: ListTile(
                              onTap: () => _showTaskModal(context, todo),
                              leading: Checkbox(
                                value: todo.iscompleted,
                                activeColor: Colors.grey,
                                checkColor: Colors.black,
                                onChanged: (_) => _toggleComplete(todo),
                              ),
                              title: Text(
                                todo.title,
                                style: TextStyle(
                                  decoration: todo.iscompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: todo.iscompleted
                                      ? Colors.grey
                                      : Colors.white,
                                ),
                              ),
                              subtitle: todo.description != null && todo.description!.isNotEmpty
                                  ? Text(
                                      todo.description!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: todo.iscompleted
                                            ? Colors.grey.shade700
                                            : Colors.grey,
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero), // Sharp edges
        onPressed: () => _showTaskModal(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}