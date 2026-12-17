import 'package:material_ui/material_ui.dart';

import '../state/todo_scope.dart';

/// «виконано N з M» в AppBar.
class CompletedCounter extends StatelessWidget {
  const CompletedCounter({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('build: CompletedCounter');
    final model = TodoScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Center(child: Text('виконано ${model.doneCount} з ${model.total}')),
    );
  }
}
