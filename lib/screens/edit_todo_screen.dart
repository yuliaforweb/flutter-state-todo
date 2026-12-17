// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../state/todo_scope.dart';

class EditTodoScreen extends StatefulWidget {
  const EditTodoScreen({super.key, required this.todoId});

  final int todoId;

  @override
  State<EditTodoScreen> createState() => _EditTodoScreenState();
}

class _EditTodoScreenState extends State<EditTodoScreen> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  String? _error;

  @override
  void initState() {
    super.initState();
    // читаємо один раз для початкових значень, слідкувати за моделлю тут не треба
    final todo = TodoScope.of(context, listen: false).byId(widget.todoId);
    _title = TextEditingController(text: todo?.title ?? '');
    _description = TextEditingController(text: todo?.description ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Назва не може бути порожньою');
      return;
    }
    final model = TodoScope.of(context, listen: false);
    final todo = model.byId(widget.todoId);
    if (todo != null) {
      model.update(todo.copyWith(title: title, description: _description.text.trim()));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build: EditTodoScreen');
    return Scaffold(
      appBar: AppBar(title: const Text('Редагування')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              key: const Key('edit-title'),
              controller: _title,
              decoration: InputDecoration(
                labelText: 'Назва',
                errorText: _error,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('edit-description'),
              controller: _description,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Опис',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('save-button'),
                onPressed: _save,
                child: const Text('Зберегти'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
