// ignore_for_file: deprecated_member_use
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:todo_state/app.dart';

/// Збирає рядки debugPrint('build: ...') між діями й друкує їх для README.
final _log = <String>[];

List<String> _take() {
  final copy = List<String>.from(_log);
  _log.clear();
  return copy;
}

void main() {
  testWidgets('що перебудовується після кожної дії', (tester) async {
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) _log.add(message);
    };
    // debugPrint треба повернути ще в тілі тесту: перевірка інваріантів іде до tearDown
    try {
      await _scenario(tester);
    } finally {
      debugPrint = original;
    }
  });
}

Future<void> _scenario(WidgetTester tester) async {
  await tester.pumpWidget(const TodoApp());
  await tester.pump();
  final start = _take();

  // додаємо дві справи
  for (final name in ['Перша', 'Друга']) {
    await tester.enterText(find.byKey(const Key('title-field')), name);
    await tester.tap(find.byKey(const Key('add-button')));
    await tester.pump();
  }
  _take();

  // 1. друкуємо в полі нової справи, нічого не додаючи
  await tester.enterText(find.byKey(const Key('title-field')), 'щось ще');
  await tester.pump();
  final typing = _take();

  // 2. позначаємо одну справу
  await tester.tap(find.byType(Checkbox).first);
  await tester.pump();
  final toggle = _take();

  // 3. міняємо фільтр
  await tester.tap(find.text('Активні'));
  await tester.pump();
  final filter = _take();

  // ignore: avoid_print
  print('--- старт ---\n${start.join('\n')}');
  // ignore: avoid_print
  print('--- друк у полі ---\n${typing.isEmpty ? '(нічого)' : typing.join('\n')}');
  // ignore: avoid_print
  print('--- позначили справу ---\n${toggle.join('\n')}');
  // ignore: avoid_print
  print('--- фільтр "Активні" ---\n${filter.join('\n')}');

  expect(typing, isEmpty, reason: 'друк у полі не має чіпати список');
  expect(toggle, contains('build: CompletedCounter'));
  expect(toggle, contains('build: TodoListView'));
  expect(toggle, isNot(contains('build: AddTodoForm')));
  expect(toggle, isNot(contains('build: TodoListScreen')));
  expect(filter, contains('build: TodoListScreen'));
  expect(filter, isNot(contains('build: AddTodoForm')));
}
