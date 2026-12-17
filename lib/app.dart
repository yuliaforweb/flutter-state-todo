// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'screens/todo_list_screen.dart';
import 'state/todo_model.dart';
import 'state/todo_scope.dart';

/// Етап 2: TodoApp лише створює модель і віддає її вниз через TodoScope.
class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  final _model = TodoModel();

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TodoScope(
      model: _model,
      child: MaterialApp(
        title: 'Список справ',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const TodoListScreen(),
      ),
    );
  }
}
