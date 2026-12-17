// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../state/todo_scope.dart';
import 'todo_tile.dart';

/// Список під фільтр. Це єдине місце на екрані списку, яке стежить за моделлю.
class TodoListView extends StatelessWidget {
  const TodoListView({super.key, required this.filter});

  final TodoFilter filter;

  @override
  Widget build(BuildContext context) {
    debugPrint('build: TodoListView');
    final visible = TodoScope.of(context).todos.where(filter.matches).toList();

    if (visible.isEmpty) {
      return const Center(child: Text('Тут поки нічого'));
    }
    return ListView.builder(
      itemCount: visible.length,
      itemBuilder: (context, i) => TodoTile(todo: visible[i]),
    );
  }
}
