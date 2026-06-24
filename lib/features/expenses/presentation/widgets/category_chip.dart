import 'package:flutter/material.dart';

import '../../../../core/utils/category_utils.dart';
import '../../domain/entities/expense.dart';

class CategoryFilterChip extends StatelessWidget {
  const CategoryFilterChip({
    super.key,
    required this.category,
    required this.selected,
    required this.onSelected,
  });

  final Category category;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(category.color);

    return FilterChip(
      selected: selected,
      showCheckmark: false,
      label: Text(category.name),
      avatar: Icon(
        categoryIcon(category.icon),
        size: 18,
        color: selected ? Colors.white : color,
      ),
      selectedColor: color,
      backgroundColor: color.withValues(alpha: 0.12),
      labelStyle: TextStyle(
        color: selected ? Colors.white : color,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(color: color.withValues(alpha: 0.3)),
      onSelected: onSelected,
    );
  }
}

class CategoryDisplayChip extends StatelessWidget {
  const CategoryDisplayChip({
    super.key,
    required this.category,
    this.onDelete,
  });

  final Category category;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(category.color);

    return Chip(
      avatar: Icon(categoryIcon(category.icon), size: 18, color: color),
      label: Text(category.name),
      backgroundColor: color.withValues(alpha: 0.12),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
      side: BorderSide(color: color.withValues(alpha: 0.3)),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      onDeleted: onDelete,
      deleteIconColor: color,
    );
  }
}

class CategoryAddChip extends StatelessWidget {
  const CategoryAddChip({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.add_rounded, size: 18),
      label: const Text('Add Category'),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
    );
  }
}
