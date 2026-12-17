// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../screens/edit_todo_screen.dart';
import '../state/todo_scope.dart';

/// Рядок списку. Дії бере прямо з TodoScope, тому колбеки через батьків не передаються.
class TodoTile extends StatelessWidget {
  const TodoTile({super.key, required this.todo});

  final Todo todo;

  void _onDismissed(BuildContext context) {
    final model = TodoScope.of(context, listen: false);
    final index = model.remove(todo.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('«${todo.title}» видалено'),
        action: SnackBarAction(
          label: 'Скасувати',
          onPressed: () => model.restore(todo, index),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build: TodoTile#${todo.id}');
    final scheme = Theme.of(context).colorScheme;
    Widget swipeBackground(Alignment alignment) => Container(
          color: scheme.errorContainer,
          alignment: alignment,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
        );

    return Dismissible(
      key: ValueKey('todo-${todo.id}'),
      onDismissed: (_) => _onDismissed(context),
      background: swipeBackground(Alignment.centerLeft),
      secondaryBackground: swipeBackground(Alignment.centerRight),
      child: ListTile(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => EditTodoScreen(todoId: todo.id),
        )),
        leading: Checkbox(
          value: todo.done,
          onChanged: (_) => TodoScope.of(context, listen: false).toggle(todo.id),
        ),
        title: Text(
          todo.title,
          style: todo.done
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: scheme.onSurfaceVariant,
                )
              : null,
        ),
        subtitle: todo.description.isEmpty ? null : Text(todo.description),
      ),
    );
  }
}
