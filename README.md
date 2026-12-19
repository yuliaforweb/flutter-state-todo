# Список справ: два етапи керування станом

Практична 6, **варіант 2** (Список справ). Пакетів для стану тут немає: спочатку стан піднятий до спільного предка й передається конструкторами, потім перенесений в `ChangeNotifier` + `InheritedNotifier`.

Роботу зроблено у два етапи, кожен позначений git-тегом:

| Тег | Що там |
|---|---|
| `stage-1-lifting` | список справ живе в `State` віджета `TodoApp`; екрани отримують його через конструктор, а зміни повертають колбеками (`setState`) |
| `stage-2-inherited` | список переїхав у `TodoModel extends ChangeNotifier`, його віддає `TodoScope extends InheritedNotifier` зі статичним `of(context)`, проміжні віджети нічого не передають |

Подивитись обидва етапи: `git checkout stage-1-lifting`, потім `git checkout stage-2-inherited`.

## Що вміє

- Додати справу (назва обов'язкова, опис ні; порожня назва дає помилку під полем).
- Позначити виконаною чекбоксом.
- Видалити свайпом у будь-який бік; у `SnackBar` є «Скасувати», яке повертає справу на те саме місце.
- Фільтр «Усі / Активні / Виконані».
- Тап по справі відкриває екран редагування, після збереження зміни одразу видно в списку.
- В `AppBar` написано «виконано N з M».

## Структура

```
lib/
  models/    todo.dart (Todo з copyWith, TodoFilter)
  state/     todo_model.dart, todo_scope.dart        (з етапу 2)
  screens/   todo_list_screen.dart, edit_todo_screen.dart
  widgets/   add_todo_form, filter_bar, todo_list_view, todo_tile, completed_counter
  app.dart   main.dart
test/        сценарії, модель, журнал перебудов
```

`Todo` - незмінний клас, зміни йдуть через `copyWith`. `TodoModel` має методи `add`, `toggle`, `update`, `remove`, `restore`. `remove` повертає індекс, з якого справу видалили, а `restore(todo, index)` ставить її назад на те саме місце.

## Таблиця стану

| Дані | Де живуть | Чому саме там |
|---|---|---|
| список справ | етап 1: `State` у `TodoApp`; етап 2: `TodoModel` | потрібен списку, лічильнику в `AppBar` і екрану редагування, тобто кільком екранам |
| обраний фільтр | `State` у `TodoListScreen` | потрібен лише цьому екрану, на екран редагування він не впливає |
| текст у полях нової справи та помилка | `State` у `AddTodoForm` | живе тільки доти, доки людина друкує, ніхто інший його не читає |
| текст у полях редагування та помилка | `State` у `EditTodoScreen` | те саме; в модель потрапляє тільки після «Зберегти» |
| `TextEditingController`-и | `State` відповідних форм, `dispose()` у кінці | контролер належить полю, закриваємо разом із ним |
| лічильник «виконано N з M» | не зберігається | обчислюється з списку (`doneCount`, `total`), окремого поля немає, щоб не розійшлось |

## Журнал перебудов (етап 2)

У `build()` ключових віджетів стоїть `debugPrint('build: <Віджет>')`. Тест `test/rebuild_log_test.dart` збирає ці рядки між діями. Це справжній вивід `flutter test`:

```
--- старт ---
build: TodoListScreen
build: AddTodoForm
build: FilterBar
build: TodoListView
build: CompletedCounter
--- друк у полі нової справи (нічого не додавали) ---
(нічого)
--- позначили одну справу (в списку їх 2) ---
build: TodoListView
build: TodoTile#1
build: TodoTile#2
build: CompletedCounter
--- фільтр «Активні» ---
build: TodoListScreen
build: FilterBar
build: TodoListView
build: TodoTile#2
```

Що з цього видно:

- Після позначення справи **не** перебудовуються `TodoListScreen` і `AddTodoForm`, тому введений у поле текст не страждає (це і є «що показати» для варіанта). Перебудовується тільки список і лічильник, бо тільки вони викликають `TodoScope.of(context)`.
- Друк у полі взагалі нічого не перебудовує за межами самого `TextField`.
- Недолік: `TodoTile#2` теж перебудувався, хоча його справа не змінювалась. Плитки створюються заново в `TodoListView`, а `Todo` в них передається не через `const`. Можна було б обгорнути плитку в окремий віджет із порівнянням, але для списку справ це завелика складність.
- Зміна фільтра перебудовує `TodoListScreen`, бо фільтр - це його `setState`. `AddTodoForm` лишається `const` і не чіпається.

## Запуск

```
flutter pub get
flutter run
flutter analyze
flutter test
```

`flutter analyze` без зауважень, `flutter test` - 16 тестів, усі проходять.

Залежностей, крім самого Flutter SDK, у `pubspec.yaml` немає. На моїй версії Flutter `package:flutter/material.dart` позначений застарілим, тому спершу я брала `material_ui`, але умова каже «лише Flutter SDK», тож повернулась до SDK-імпорту. Моделі й стан (`todo.dart`, `todo_model.dart`, `todo_scope.dart`) імпортують лише `flutter/widgets.dart`, а в файлах з Material-віджетами на початку стоїть `// ignore_for_file: deprecated_member_use`, щоб `flutter analyze` лишився чистим.

## Труднощі

- `InheritedNotifier` перебудовує всіх, хто викликав `of(context)` із підпискою. Для тапу по чекбоксу це зайве (малюватися нема чого), тому додала параметр `listen`: у обробниках викликаю `TodoScope.of(context, listen: false)`.
- У тесті журналу `debugPrint` треба повернути на місце ще в тілі тесту, а не в `tearDown`: `flutter_test` перевіряє це раніше й падає з помилкою про змінену debug-змінну.
- Щоб `AddTodoForm` не перебудовувався, довелось прибрати з нього параметр-колбек: з колбеком його не можна було б зробити `const`.

## Скріншоти

Знімки зі збірки для web у вузькому вікні.

- [Порожній список](docs/screenshots/01-empty.png)
- [Заповнена форма нової справи](docs/screenshots/02-form-filled.png)
- [Три справи в списку](docs/screenshots/03-list.png)
- [Дві справи позначено виконаними](docs/screenshots/04-done.png)
- [Фільтр «Активні»](docs/screenshots/05-filter-active.png)
- [Фільтр «Виконані»](docs/screenshots/06-filter-done.png)

## Декларація використання ШІ

Під час роботи користувалася ШІ (Claude) для структуризації, перевірки на помилки, налагодження коду та як довідником.
