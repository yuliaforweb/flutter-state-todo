// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/todo.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key, required this.selected, required this.onChanged});

  final TodoFilter selected;
  final ValueChanged<TodoFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    debugPrint('build: FilterBar');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SegmentedButton<TodoFilter>(
        showSelectedIcon: false,
        segments: [
          for (final f in TodoFilter.values) ButtonSegment(value: f, label: Text(f.label)),
        ],
        selected: {selected},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}
