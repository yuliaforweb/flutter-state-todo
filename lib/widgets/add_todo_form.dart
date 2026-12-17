// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../state/todo_scope.dart';

/// Поле для нової справи. Текст і помилка - ефемерний стан, тому живуть тут, у setState.
class AddTodoForm extends StatefulWidget {
  const AddTodoForm({super.key});

  @override
  State<AddTodoForm> createState() => _AddTodoFormState();
}

class _AddTodoFormState extends State<AddTodoForm> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Напишіть, що треба зробити');
      return;
    }
    TodoScope.of(context, listen: false).add(title, _description.text.trim());
    _title.clear();
    _description.clear();
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build: AddTodoForm');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('title-field'),
                  controller: _title,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Нова справа',
                    errorText: _error,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: IconButton.filled(
                  key: const Key('add-button'),
                  onPressed: _submit,
                  icon: const Icon(Icons.add),
                  tooltip: 'Додати',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('description-field'),
            controller: _description,
            decoration: const InputDecoration(
              labelText: 'Опис (можна не писати)',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
    );
  }
}
