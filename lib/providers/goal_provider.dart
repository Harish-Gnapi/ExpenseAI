import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/goal.dart';
import '../models/goal_contribution.dart';
import '../services/goal_service.dart';
import '../services/push_notification_service.dart';
import '../services/supabase_service.dart';

class GoalProvider extends ChangeNotifier {
  List<FinancialGoal> _goals = [];
  bool _isLoading = false;
  String? _error;

  // Per-goal contributions cache
  final Map<String, List<GoalContribution>> _contributions = {};
  // AI coaching text per goal
  final Map<String, String> _aiCoaching = {};

  List<FinancialGoal> get goals => _goals;
  bool get isLoading => _isLoading;
  String? get error => _error;

  GoalProvider() {
    SupabaseService.client.auth.onAuthStateChange.listen((event) {
      if (event.event == AuthChangeEvent.signedIn) {
        load();
      } else if (event.event == AuthChangeEvent.signedOut) {
        _reset();
      }
    });
    final session = SupabaseService.client.auth.currentSession;
    if (session != null) load();
  }

  void reset() {
    _reset();
  }

  void _reset() {
    _goals = [];
    _contributions.clear();
    _aiCoaching.clear();
    _error = null;
    notifyListeners();
  }

  Future<void> load() async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _goals = await GoalService.fetchGoals(userId);
    } catch (e, s) {
      debugPrint('GOAL LOAD ERROR: $e\n$s');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<FinancialGoal?> addGoal(FinancialGoal goal) async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return null;
    try {
      final created = await GoalService.createGoal(
          FinancialGoal(
            id: '',
            userId: userId,
            title: goal.title,
            targetAmount: goal.targetAmount,
            currentAmount: 0,
            deadline: goal.deadline,
            iconName: goal.iconName,
            colorHex: goal.colorHex,
            createdAt: DateTime.now(),
            frequency: goal.frequency,
          ));
      _goals.insert(0, created);
      notifyListeners();
      return created;
    } catch (e, s) {
      debugPrint('GOAL ADD ERROR: $e\n$s');
      return null;
    }
  }

  Future<void> deleteGoal(String goalId) async {
    await GoalService.deleteGoal(goalId);
    _goals.removeWhere((g) => g.id == goalId);
    _contributions.remove(goalId);
    _aiCoaching.remove(goalId);
    notifyListeners();
  }

  // ── Contributions ────────────────────────────────────────────────────────

  List<GoalContribution> contributionsFor(String goalId) =>
      _contributions[goalId] ?? [];

  Future<void> loadContributions(String goalId) async {
    try {
      _contributions[goalId] = await GoalService.fetchContributions(goalId);
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> addContribution({
    required String goalId,
    required double amount,
    String? note,
  }) async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return false;

    try {
      final contribution = await GoalService.addContribution(
        GoalContribution(
          id: '',
          userId: userId,
          goalId: goalId,
          amount: amount,
          note: note,
          date: DateTime.now(),
          createdAt: DateTime.now(),
        ),
      );

      // Update local contributions cache
      _contributions[goalId] = [
        contribution,
        ...(_contributions[goalId] ?? []),
      ];

      // Recalculate goal total
      final newTotal = await GoalService.recalculateGoalAmount(goalId);
      final goalIndex = _goals.indexWhere((g) => g.id == goalId);
      if (goalIndex != -1) {
        final goal = _goals[goalIndex];
        final prevPercent = goal.progressPercent;
        final updated = goal.copyWith(currentAmount: newTotal);
        _goals[goalIndex] = updated;

        // Milestone notifications
        final newPercent = updated.progressPercent;
        if (prevPercent < 0.5 && newPercent >= 0.5) {
          await PushNotificationService.sendGoalMilestone(
              goalTitle: goal.title, percent: 0.5);
        }
        if (newPercent >= 1.0 && !goal.isCompleted) {
          await GoalService.markCompleted(goalId);
          _goals[goalIndex] = updated.copyWith(isCompleted: true);
          await PushNotificationService.sendGoalMilestone(
              goalTitle: goal.title, percent: 1.0);
        }
      }

      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> deleteContribution(
      String goalId, String contributionId) async {
    await GoalService.deleteContribution(contributionId);
    _contributions[goalId]?.removeWhere((c) => c.id == contributionId);
    // Recalculate
    final newTotal = await GoalService.recalculateGoalAmount(goalId);
    final idx = _goals.indexWhere((g) => g.id == goalId);
    if (idx != -1) {
      _goals[idx] = _goals[idx].copyWith(currentAmount: newTotal);
    }
    notifyListeners();
  }

  // ── AI coaching ──────────────────────────────────────────────────────────

  void setAiCoaching(String goalId, String coaching) {
    _aiCoaching[goalId] = coaching;
    notifyListeners();
  }

  String? aiCoachingFor(String goalId) => _aiCoaching[goalId];

  // ── Salary auto-contribute ───────────────────────────────────────────────

  /// When salary is detected, offer to auto-contribute to active goals.
  List<FinancialGoal> get activeGoals =>
      _goals.where((g) => !g.isCompleted).toList();
}
