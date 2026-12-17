import 'package:material_ui/material_ui.dart';

import '../models/todo.dart';

/// Етап 2: стан застосунку - тут, а не в State якогось віджета.
/// Кожен метод, що щось міняє, оповіщує слухачів.
class TodoModel extends ChangeNotifier {
  List<Todo> _todos = const [];
  int _nextId = 1;

  List<Todo> get todos => _todos;

  int get total => _todos.length;

  int get doneCount => _todos.where((t) => t.done).length;

  Todo? byId(int id) {
    for (final t in _todos) {
      if (t.id == id) return t;
    }
    return null;
  }

  void add(String title, String description) {
    _todos = [..._todos, Todo(id: _nextId++, title: title, description: description)];
    notifyListeners();
  }

  void toggle(int id) {
    _todos = [for (final t in _todos) t.id == id ? t.copyWith(done: !t.done) : t];
    notifyListeners();
  }

  void update(Todo todo) {
    _todos = [for (final t in _todos) t.id == todo.id ? todo : t];
    notifyListeners();
  }

  /// Повертає, з якої позиції видалили, щоб restore поставив справу назад.
  int remove(int id) {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index == -1) return -1;
    _todos = [for (final t in _todos) if (t.id != id) t];
    notifyListeners();
    return index;
  }

  void restore(Todo todo, int index) {
    final copy = [..._todos];
    copy.insert(index.clamp(0, copy.length), todo);
    _todos = copy;
    notifyListeners();
  }
}
