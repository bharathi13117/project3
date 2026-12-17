import 'package:flutter/material.dart';

void main() => runApp(const TodoApp());

// ---------- Model (kept separate from the widgets) ----------
class Todo {
  final String title;
  bool done;

  Todo(this.title, {this.done = false});
}

// ---------- App ----------
class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'To-Do List',
      theme: ThemeData(
        colorSchemeSeed: Colors.blueGrey,
        useMaterial3: true,
      ),
      home: const TodoPage(),
    );
  }
}

// ---------- Screen ----------
class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final List<Todo> _todos = [];
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose(); // always dispose controllers
    super.dispose();
  }

  // Add a task: trim spaces and ignore empty / blank text.
  void _addTodo() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _todos.add(Todo(text)));
    _controller.clear();
  }

  void _toggle(Todo todo, bool? value) {
    setState(() => todo.done = value ?? false);
  }

  // Remove by object (not by index) so it is always the right item.
  void _remove(Todo todo) {
    setState(() => _todos.remove(todo));
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _todos.where((t) => !t.done).length;

    return Scaffold(
      appBar: AppBar(
        title: Text('To-Do ($remaining left)'), // (1) counter
      ),
      body: Column(
        children: [
          _buildInputRow(), // (2) text field + add button
          const Divider(height: 1),
          Expanded(
            child: _todos.isEmpty ? _buildEmptyState() : _buildList(),
          ),
        ],
      ),
    );
  }

  // (2) Add field + button
  Widget _buildInputRow() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: (_) => _addTodo(), // Enter key also adds
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                hintText: 'New task',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: _addTodo,
            icon: const Icon(Icons.add),
            tooltip: 'Add task',
          ),
        ],
      ),
    );
  }

  // (4) Empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.assignment_outlined,
              size: 72, color: Theme.of(context).disabledColor),
          const SizedBox(height: 12),
          const Text('Nothing to do. Add a task!',
              style: TextStyle(fontSize: 17)),
        ],
      ),
    );
  }

  // (3) + (5) List with checkbox tiles and swipe to delete
  Widget _buildList() {
    return ListView.builder(
      itemCount: _todos.length,
      itemBuilder: (context, index) {
        final todo = _todos[index];
        return Dismissible(
          key: ObjectKey(todo), // unique key per item
          direction: DismissDirection.endToStart, // swipe left
          onDismissed: (_) => _remove(todo),
          background: Container(
            color: Colors.red.shade400,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.delete, color: Colors.white),
                SizedBox(width: 6),
                Text('Delete',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          child: CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            value: todo.done,
            onChanged: (v) => _toggle(todo, v),
            title: Text(
              todo.title,
              style: TextStyle(
                decoration: todo.done ? TextDecoration.lineThrough : null,
                color: todo.done ? Colors.grey : null,
              ),
            ),
          ),
        );
      },
    );
  }
}