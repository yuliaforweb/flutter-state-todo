import 'package:material_ui/material_ui.dart';

import 'todo_model.dart';

/// Віддає TodoModel всьому піддереву. Віджет, який викликав of(context),
/// сам перебудується при зміні моделі; решта - ні.
class TodoScope extends InheritedNotifier<TodoModel> {
  const TodoScope({super.key, required TodoModel model, required super.child})
      : super(notifier: model);

  /// listen: false - коли модель потрібна лише для дії (тап, збереження), а не для малювання.
  static TodoModel of(BuildContext context, {bool listen = true}) {
    final TodoScope? scope = listen
        ? context.dependOnInheritedWidgetOfExactType<TodoScope>()
        : context.getInheritedWidgetOfExactType<TodoScope>();
    assert(scope != null, 'TodoScope не знайдено над цим віджетом');
    return scope!.notifier!;
  }
}
