import 'package:flutter/material.dart';

/// User-defined category that supplements the built-in ExpenseCategory enum
class CustomCategory {
  final String id;
  final String userId;
  final String name;
  final int iconCodePoint;
  final String iconFontFamily;
  final int colorValue;

  const CustomCategory({
    required this.id,
    required this.userId,
    required this.name,
    required this.iconCodePoint,
    this.iconFontFamily = 'MaterialIcons',
    required this.colorValue,
  });

  IconData get icon => IconData(iconCodePoint, fontFamily: iconFontFamily);
  Color get color => Color(colorValue);

  factory CustomCategory.fromJson(Map<String, dynamic> json) => CustomCategory(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        name: json['name'] as String,
        iconCodePoint: json['icon_codepoint'] as int,
        iconFontFamily:
            json['icon_font_family'] as String? ?? 'MaterialIcons',
        colorValue: json['color_value'] as int,
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'name': name,
        'icon_codepoint': iconCodePoint,
        'icon_font_family': iconFontFamily,
        'color_value': colorValue,
      };
}
