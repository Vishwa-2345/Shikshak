import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';

class ActivityTypeSelector extends StatelessWidget {
  final String selected;
  final String lang;
  final ValueChanged<String> onSelect;

  const ActivityTypeSelector({
    super.key,
    required this.selected,
    required this.lang,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final types = ['photo', 'video', 'worksheet', 'group_activity'];
    final labels = ['Photo', 'Video', 'Worksheet', 'Group Activity'];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(types.length, (i) {
        final isSelected = types[i] == selected;
        return GestureDetector(
          onTap: () => onSelect(types[i]),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.amber : AppColors.cream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              labels[i],
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppColors.slateMid,
              ),
            ),
          ),
        );
      }),
    );
  }
}
