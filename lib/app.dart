import 'package:material_ui/material_ui.dart';

import 'models/todo.dart';
import 'screens/todo_list_screen.dart';

/// Етап 1: спільний предок усіх екранів. Список справ живе тут і
/// передається вниз конструкторами, а зміни йдуть угору колбеками.
class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  List<Todo> _todos = const [];
  int _nextId = 1;

  void _add(String title, String description) {
    setState(() {
      _todos = [..._todos, Todo(id: _nextId++, title: title, description: description)];
    });
  }

  void _toggle(int id) {
    setState(() {
      _todos = [for (final t in _todos) t.id == id ? t.copyWith(done: !t.done) : t];
    });
  }

  void _update(Todo todo) {
    setState(() {
      _todos = [for (final t in _todos) t.id == todo.id ? todo : t];
    });
  }

  /// Повертає позицію, з якої видалили, щоб справу можна було повернути на місце.
  int _remove(int id) {
    final index = _todos.indexWhere((t) => t.id == id);
    setState(() {
      _todos = [for (final t in _todos) if (t.id != id) t];
    });
    return index;
  }

  void _restore(Todo todo, int index) {
    setState(() {
      final copy = [..._todos];
      copy.insert(index.clamp(0, copy.length), todo);
      _todos = copy;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Список справ',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: TodoListScreen(
        todos: _todos,
        onAdd: _add,
        onToggle: _toggle,
        onUpdate: _update,
        onRemove: _remove,
        onRestore: _restore,
      ),
    );
  }
}
