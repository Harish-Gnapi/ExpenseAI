import 'package:flutter/material.dart';

enum AchievementType { streak, savings, budgeting, category, special }

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final AchievementType type;
  final int points;
  final int levelRequired;
  bool isUnlocked;
  DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.type,
    required this.points,
    this.levelRequired = 1,
    this.isUnlocked = false,
    this.unlockedAt,
  });
}

final List<Achievement> defaultAchievements = [
  Achievement(
    id: 'streak_3',
    title: '3 Day Streak',
    description: 'Log expenses for 3 consecutive days',
    icon: Icons.local_fire_department_rounded,
    type: AchievementType.streak,
    points: 50,
  ),
  Achievement(
    id: 'streak_7',
    title: 'Week Warrior',
    description: 'Log expenses for 7 consecutive days',
    icon: Icons.flash_on_rounded,
    type: AchievementType.streak,
    points: 200,
  ),
  Achievement(
    id: 'budget_master',
    title: 'Budget Master',
    description: 'Stay within budget for a whole month',
    icon: Icons.account_balance_wallet_rounded,
    type: AchievementType.budgeting,
    points: 500,
  ),
  Achievement(
    id: 'savings_expert',
    title: 'Savings Expert',
    description: 'Save more than 20% of your income',
    icon: Icons.trending_up_rounded,
    type: AchievementType.savings,
    points: 300,
  ),
  Achievement(
    id: 'category_diverse',
    title: 'Category Explorer',
    description: 'Log expenses in 5 different categories',
    icon: Icons.category_rounded,
    type: AchievementType.category,
    points: 100,
  ),
  Achievement(
    id: 'consistent_saver',
    title: 'Consistent Saver',
    description: 'Maintain a 12-week savings streak',
    icon: Icons.local_fire_department_rounded,
    type: AchievementType.streak,
    points: 1000,
  ),
];
