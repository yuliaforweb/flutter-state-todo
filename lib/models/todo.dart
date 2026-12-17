import 'package:material_ui/material_ui.dart';

/// Одна справа. Незмінна: щоб щось поміняти, робимо copyWith.
@immutable
class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.description = '',
    this.done = false,
  });

  final int id;
  final String title;
  final String description;
  final bool done;

  Todo copyWith({String? title, String? description, bool? done}) => Todo(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        done: done ?? this.done,
      );

  @override
  bool operator ==(Object other) =>
      other is Todo &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.done == done;

  @override
  int get hashCode => Object.hash(id, title, description, done);
}

enum TodoFilter {
  all('Усі'),
  active('Активні'),
  completed('Виконані');

  const TodoFilter(this.label);
  final String label;

  bool matches(Todo t) => switch (this) {
        TodoFilter.all => true,
        TodoFilter.active => !t.done,
        TodoFilter.completed => t.done,
      };
}
