// ignore_for_file: deprecated_member_use
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:todo_state/app.dart';

Future<void> addTodo(WidgetTester t, String title, {String description = ''}) async {
  await t.enterText(find.byKey(const Key('title-field')), title);
  if (description.isNotEmpty) {
    await t.enterText(find.byKey(const Key('description-field')), description);
  }
  await t.tap(find.byKey(const Key('add-button')));
  await t.pump();
}

void main() {
  testWidgets('порожня назва - помилка, справа не додається', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await tester.tap(find.byKey(const Key('add-button')));
    await tester.pump();
    expect(find.text('Напишіть, що треба зробити'), findsOneWidget);
    expect(find.text('виконано 0 з 0'), findsOneWidget);
  });

  testWidgets('додавання з описом, поле очищується', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await addTodo(tester, 'Купити молоко', description: 'у АТБ');
    expect(find.text('Купити молоко'), findsOneWidget);
    expect(find.text('у АТБ'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('title-field'))).controller!.text, '');
  });

  testWidgets('позначення виконаною міняє лічильник у AppBar', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await addTodo(tester, 'Раз');
    await addTodo(tester, 'Два');
    expect(find.text('виконано 0 з 2'), findsOneWidget);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(find.text('виконано 1 з 2'), findsOneWidget);
  });

  testWidgets('фільтр показує тільки потрібні справи', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await addTodo(tester, 'Перша');
    await addTodo(tester, 'Друга');
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();

    await tester.tap(find.text('Виконані'));
    await tester.pump();
    expect(find.text('Перша'), findsOneWidget);
    expect(find.text('Друга'), findsNothing);

    await tester.tap(find.text('Активні'));
    await tester.pump();
    expect(find.text('Перша'), findsNothing);
    expect(find.text('Друга'), findsOneWidget);
  });

  testWidgets('свайп видаляє, «Скасувати» повертає на те саме місце', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await addTodo(tester, 'Перша');
    await addTodo(tester, 'Друга');

    await tester.drag(find.text('Перша'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Перша'), findsNothing);
    expect(find.text('виконано 0 з 1'), findsOneWidget);

    await tester.tap(find.text('Скасувати'));
    await tester.pumpAndSettle();
    final first = tester.getTopLeft(find.text('Перша')).dy;
    final second = tester.getTopLeft(find.text('Друга')).dy;
    expect(first, lessThan(second));
    expect(find.text('виконано 0 з 2'), findsOneWidget);
  });

  testWidgets('редагування одразу видно в списку', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await addTodo(tester, 'Стара назва');
    await tester.tap(find.text('Стара назва'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('edit-title')), 'Нова назва');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Нова назва'), findsOneWidget);
    expect(find.text('Стара назва'), findsNothing);
  });

  testWidgets('редагування з порожньою назвою не зберігається', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await addTodo(tester, 'Щось');
    await tester.tap(find.text('Щось'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('edit-title')), '  ');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pump();
    expect(find.text('Назва не може бути порожньою'), findsOneWidget);
  });
}
