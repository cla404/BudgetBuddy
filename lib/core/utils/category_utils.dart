import 'package:flutter/material.dart';

IconData categoryIcon(String? icon) {
  switch (icon) {
    case 'restaurant':
      return Icons.restaurant_rounded;
    case 'directions_car':
      return Icons.directions_car_rounded;
    case 'shopping_bag':
      return Icons.shopping_bag_rounded;
    case 'receipt_long':
      return Icons.receipt_long_rounded;
    case 'movie':
      return Icons.movie_rounded;
    case 'favorite':
      return Icons.favorite_rounded;
    default:
      return Icons.category_rounded;
  }
}

Color categoryColor(String? hex) {
  if (hex == null || hex.isEmpty) return Colors.grey;
  return Color(int.parse(hex.replaceFirst('#', '0xFF')));
}

String capitalizeCategoryName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return trimmed;
  return trimmed[0].toUpperCase() + trimmed.substring(1);
}
