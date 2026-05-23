// ── filename: lib/providers/gamification_provider.dart ──
import 'package:flutter/material.dart';
import '../models/achievement.dart';

class GamificationProvider with ChangeNotifier {
  int _totalPoints = 0;
  int _level = 1;
  int _streakCount = 0;
  DateTime? _lastLoggedDate;
  List<Achievement> _achievements = List.from(defaultAchievements);

  int get totalPoints => _totalPoints;
  int get level => _level;
  int get streakCount => _streakCount;
  List<Achievement> get achievements => _achievements;
  List<Achievement> get unlockedAchievements => _achievements.where((a) => a.isUnlocked).toList();

  void reset() {
    _totalPoints = 0;
    _level = 1;
    _streakCount = 0;
    _lastLoggedDate = null;
    _achievements = List.from(defaultAchievements);
    notifyListeners();
  }

  void addPoints(int points) {
    _totalPoints += points;
    _checkLevelUp();
    notifyListeners();
  }

  void _checkLevelUp() {
    // Basic level logic: every 1000 points = 1 level
    int newLevel = (_totalPoints / 1000).floor() + 1;
    if (newLevel > _level) {
      _level = newLevel;
      // Trigger level up animation/notification logic if needed
    }
  }

  void updateStreak(DateTime logDate) {
    if (_lastLoggedDate == null) {
      _streakCount = 1;
    } else {
      final difference = logDate.difference(_lastLoggedDate!).inDays;
      if (difference == 1) {
        _streakCount++;
      } else if (difference > 1) {
        _streakCount = 1;
      }
    }
    _lastLoggedDate = logDate;
    _checkStreakAchievements();
    notifyListeners();
  }

  void _checkStreakAchievements() {
    if (_streakCount >= 3) unlockAchievement('streak_3');
    if (_streakCount >= 7) unlockAchievement('streak_7');
  }

  void unlockAchievement(String id) {
    final index = _achievements.indexWhere((a) => a.id == id);
    if (index != -1 && !_achievements[index].isUnlocked) {
      _achievements[index].isUnlocked = true;
      _achievements[index].unlockedAt = DateTime.now();
      addPoints(_achievements[index].points);
      notifyListeners();
    }
  }
}
