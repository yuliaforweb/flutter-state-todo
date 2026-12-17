import 'package:material_ui/material_ui.dart';

import '../models/todo.dart';

class EditTodoScreen extends StatefulWidget {
  const EditTodoScreen({super.key, required this.todo, required this.onSave});

  final Todo todo;
  final void Function(Todo todo) onSave;

  @override
  State<EditTodoScreen> createState() => _EditTodoScreenState();
}

class _EditTodoScreenState extends State<EditTodoScreen> {
  late final _title = TextEditingController(text: widget.todo.title);
  late final _description = TextEditingController(text: widget.todo.description);
  String? _error;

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
    widget.onSave(widget.todo.copyWith(title: title, description: _description.text.trim()));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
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
