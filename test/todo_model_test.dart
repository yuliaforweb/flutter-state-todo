import 'package:flutter_test/flutter_test.dart';
import 'package:todo_state/models/todo.dart';
import 'package:todo_state/state/todo_model.dart';

void main() {
  late TodoModel model;
  late int notified;

  setUp(() {
    model = TodoModel();
    notified = 0;
    model.addListener(() => notified++);
  });

  test('add додає справу з унікальним id і сповіщає', () {
    model.add('А', '');
    model.add('Б', 'опис');
    expect(model.todos.map((t) => t.id).toSet().length, 2);
    expect(model.todos.last.description, 'опис');
    expect(notified, 2);
  });

  test('toggle перемикає і рахує виконані', () {
    model.add('А', '');
    final id = model.todos.first.id;
    model.toggle(id);
    expect(model.doneCount, 1);
    model.toggle(id);
    expect(model.doneCount, 0);
  });

  test('update міняє лише потрібну справу', () {
    model.add('А', '');
    model.add('Б', '');
    final first = model.todos.first;
    model.update(first.copyWith(title: 'Нова'));
    expect(model.todos.first.title, 'Нова');
    expect(model.todos.last.title, 'Б');
  });

  test('remove повертає позицію, restore ставить на місце', () {
    model.add('А', '');
    model.add('Б', '');
    model.add('В', '');
    final middle = model.todos[1];
    final index = model.remove(middle.id);
    expect(index, 1);
    expect(model.total, 2);
    model.restore(middle, index);
    expect(model.todos.map((t) => t.title), ['А', 'Б', 'В']);
  });

  test('remove неіснуючого id нічого не робить', () {
    model.add('А', '');
    notified = 0;
    expect(model.remove(999), -1);
    expect(notified, 0);
  });

  test('список у моделі підміняється, а не мутується', () {
    model.add('А', '');
    final before = model.todos;
    model.add('Б', '');
    expect(before.length, 1);
  });

  test('Todo незмінний: copyWith не чіпає оригінал', () {
    const t = Todo(id: 1, title: 'x');
    final done = t.copyWith(done: true);
    expect(t.done, isFalse);
    expect(done.done, isTrue);
    expect(done.id, 1);
  });

  test('фільтри', () {
    const open = Todo(id: 1, title: 'a');
    const closed = Todo(id: 2, title: 'b', done: true);
    expect(TodoFilter.all.matches(open) && TodoFilter.all.matches(closed), isTrue);
    expect(TodoFilter.active.matches(open), isTrue);
    expect(TodoFilter.active.matches(closed), isFalse);
    expect(TodoFilter.completed.matches(closed), isTrue);
  });
}
