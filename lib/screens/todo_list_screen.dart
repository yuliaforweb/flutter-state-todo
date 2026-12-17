// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../widgets/add_todo_form.dart';
import '../widgets/completed_counter.dart';
import '../widgets/filter_bar.dart';
import '../widgets/todo_list_view.dart';

/// Етап 2: екран нічого не знає про список справ, у ньому лишився тільки фільтр.
class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  TodoFilter _filter = TodoFilter.all;

  @override
  Widget build(BuildContext context) {
    debugPrint('build: TodoListScreen');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Справи'),
        actions: const [CompletedCounter()],
      ),
      body: Column(
        children: [
          const AddTodoForm(),
          FilterBar(selected: _filter, onChanged: (f) => setState(() => _filter = f)),
          Expanded(child: TodoListView(filter: _filter)),
        ],
      ),
    );
  }
}
