import 'package:material_ui/material_ui.dart';

import '../models/todo.dart';
import '../widgets/add_todo_form.dart';
import '../widgets/filter_bar.dart';
import '../widgets/todo_tile.dart';
import 'edit_todo_screen.dart';

/// Етап 1: список справ і всі дії приходять із батька через конструктор.
class TodoListScreen extends StatefulWidget {
  const TodoListScreen({
    super.key,
    required this.todos,
    required this.onAdd,
    required this.onToggle,
    required this.onUpdate,
    required this.onRemove,
    required this.onRestore,
  });

  final List<Todo> todos;
  final void Function(String title, String description) onAdd;
  final void Function(int id) onToggle;
  final void Function(Todo todo) onUpdate;
  final int Function(int id) onRemove;
  final void Function(Todo todo, int index) onRestore;

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  // фільтр - ефемерний стан, іншим екранам він не потрібен
  TodoFilter _filter = TodoFilter.all;

  @override
  Widget build(BuildContext context) {
    final done = widget.todos.where((t) => t.done).length;
    final visible = widget.todos.where(_filter.matches).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Справи'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('виконано $done з ${widget.todos.length}')),
          ),
        ],
      ),
      body: Column(
        children: [
          AddTodoForm(onAdd: widget.onAdd),
          FilterBar(selected: _filter, onChanged: (f) => setState(() => _filter = f)),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('Тут поки нічого'))
                : ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final todo = visible[i];
                      return TodoTile(
                        todo: todo,
                        onToggle: () => widget.onToggle(todo.id),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => EditTodoScreen(todo: todo, onSave: widget.onUpdate),
                        )),
                        onDismissed: () {
                          final index = widget.onRemove(todo.id);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(
                              content: Text('«${todo.title}» видалено'),
                              action: SnackBarAction(
                                label: 'Скасувати',
                                onPressed: () => widget.onRestore(todo, index),
                              ),
                            ));
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
