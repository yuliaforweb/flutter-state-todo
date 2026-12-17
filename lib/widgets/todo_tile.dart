import 'package:material_ui/material_ui.dart';

import '../models/todo.dart';

/// Рядок списку: чекбокс, назва, опис. Свайп у будь-який бік видаляє.
class TodoTile extends StatelessWidget {
  const TodoTile({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDismissed,
    required this.onTap,
  });

  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDismissed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('todo-${todo.id}'),
      onDismissed: (_) => onDismissed(),
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      secondaryBackground: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(value: todo.done, onChanged: (_) => onToggle()),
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
