// ── filename: lib/providers/coach_provider.dart ──
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/coach_goal.dart';
import '../models/coach_profile.dart';
import '../models/coach_manual_saving.dart';
import '../services/coach_service.dart';
import '../services/ai_service.dart';
import '../services/supabase_service.dart';
import '../services/expense_service.dart';
import 'package:intl/intl.dart';
import 'gamification_provider.dart';

class CoachProvider extends ChangeNotifier {
  final Uuid _uuid = const Uuid();
  final ExpenseService _expenseService = ExpenseService();

  CoachGoal? _currentGoal;
  CoachProfile? _coachProfile;
  Map<String, dynamic>? _goalPlan;
  Map<String, dynamic>? _weeklyNudges;
  double _thisWeekSavedAmount = 0.0;
  String _dataSource = 'self_reported';
  bool _isLoading = false;
  bool _isUpgradedBannerVisible = false;
  List<CoachManualSaving> _manualSavings = [];

  CoachGoal? get currentGoal => _currentGoal;
  CoachProfile? get coachProfile => _coachProfile;
  Map<String, dynamic>? get goalPlan => _goalPlan;
  Map<String, dynamic>? get weeklyNudges => _weeklyNudges;
  double get thisWeekSavedAmount => _thisWeekSavedAmount;
  String get dataSource => _dataSource;
  int get streakCount => _currentGoal?.currentStreak ?? 0;
  bool get isLoading => _isLoading;
  bool get isUpgradedBannerVisible => _isUpgradedBannerVisible;
  List<CoachManualSaving> get manualSavings => _manualSavings;

  void dismissUpgradeBanner() {
    _isUpgradedBannerVisible = false;
    notifyListeners();
  }

  void reset() {
    _currentGoal = null;
    _coachProfile = null;
    _goalPlan = null;
    _weeklyNudges = null;
    _thisWeekSavedAmount = 0.0;
    _dataSource = 'self_reported';
    _isLoading = false;
    _isUpgradedBannerVisible = false;
    _manualSavings = [];
    notifyListeners();
  }

  // ── Main Load Operation ───────────────────────────────────────────────────

  Future<void> loadData({GamificationProvider? gamification, bool forceRefresh = false}) async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      // 1. Fetch tables in parallel for sub-100ms speed
      final results = await Future.wait([
        CoachService.fetchProfile(userId),
        CoachService.fetchGoal(userId),
      ]);
      
      _coachProfile = results[0] as CoachProfile?;
      _currentGoal = results[1] as CoachGoal?;

      if (_currentGoal != null) {
        _manualSavings = await CoachService.fetchManualSavings(_currentGoal!.id);
      } else {
        _manualSavings = [];
      }

      // 2. Deletion Revert Guard (Edge case: user deletes all transactions)
      if (_coachProfile != null && _coachProfile!.upgradedToActual) {
        final reverted = await CoachService.checkTransactionDeletionRevert(
          userId,
          _coachProfile,
          _currentGoal,
        );
        if (reverted) {
          _coachProfile = await CoachService.fetchProfile(userId);
          _currentGoal = await CoachService.fetchGoal(userId);
          _goalPlan = null;
          _weeklyNudges = null;
        }
      }

      // 3. Auto-Upgrade Check (Edge case: user logs 4+ weeks of real data)
      if (_coachProfile != null && !_coachProfile!.upgradedToActual) {
        final upgraded = await CoachService.checkAutoUpgrade(
          userId,
          _coachProfile,
          _currentGoal,
        );
        if (upgraded) {
          _isUpgradedBannerVisible = true;
          _coachProfile = await CoachService.fetchProfile(userId);
          _currentGoal = await CoachService.fetchGoal(userId);
        }
      }

      // 4. Classify active spending tier
      final tierRes = await CoachService.classifyDataTier(userId);
      _dataSource = tierRes['tier'] as String;

      // Ensure that if profile upgradedToActual is true, we force actual tier
      if (_coachProfile?.upgradedToActual == true) {
        _dataSource = 'actual';
      }

      final income = _coachProfile?.monthlyIncome ?? 0.0;

      // 5. Evaluate Savings Streaks
      if (_currentGoal != null && income > 0) {
        final previousStreak = _currentGoal!.currentStreak;
        final updatedGoal = await CoachService.evaluateSavingsStreak(
          userId,
          _currentGoal!,
          income,
        );

        if (updatedGoal != null) {
          _currentGoal = updatedGoal;
          
          // Trigger streak rewards
          if (gamification != null && _currentGoal!.currentStreak > previousStreak) {
            _awardStreakRewards(previousStreak, _currentGoal!.currentStreak, gamification);
          }
        }
      }

      // 6. Dismiss core loading spinner immediately to make the UI instant!
      _isLoading = false;
      notifyListeners();

      // 7. Load AI plan and nudges in the background asynchronously!
      if (_currentGoal != null) {
        _fetchPlanAndNudges(userId, forceRefresh: forceRefresh).then((_) {
          notifyListeners();
        }).catchError((_) {});
      }
    } catch (_) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Streak Milestone & XP Rewards ─────────────────────────────────────────

  void _awardStreakRewards(int oldStreak, int newStreak, GamificationProvider gamification) {
    if (newStreak == 0) return;

    // Standard weekly successful streak increment
    gamification.addPoints(50);

    // Milestones checks
    if (newStreak == 4) {
      gamification.addPoints(200);
      gamification.unlockAchievement('consistent_saver'); // unlocks badge
    } else if (newStreak == 8) {
      gamification.addPoints(500);
      gamification.unlockAchievement('consistent_saver');
    } else if (newStreak == 12) {
      gamification.addPoints(1000);
      gamification.unlockAchievement('consistent_saver');
    }
  }

  // ── Fetch AI Plans & Nudges ───────────────────────────────────────────────

  Future<void> _fetchPlanAndNudges(String userId, {bool forceRefresh = false}) async {
    if (_currentGoal == null) return;

    final expenses = await _expenseService.getExpenses();

    // Context summary
    String spendingContext = 'No real expense records logged yet.';
    if (_dataSource != 'self_reported' && expenses.isNotEmpty) {
      spendingContext = AIService.buildContext(expenses);
    } else if (_coachProfile != null) {
      spendingContext = 'Self-reported monthly estimates: '
          'Food: ₹${_coachProfile!.foodEstimate?.toStringAsFixed(0)}, '
          'Transport: ₹${_coachProfile!.transportEstimate?.toStringAsFixed(0)}, '
          'Entertainment: ₹${_coachProfile!.entertainmentEstimate?.toStringAsFixed(0)}.';
    }

    final classification = await CoachService.classifyDataTier(userId);
    final weeks = classification['weeks'] as int? ?? 0;

    // Weekly Nudges preparations
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekMidnight = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    
    final thisWeeksExpenses = expenses.where((e) => e.date.isAfter(startOfWeekMidnight) && e.category.name != 'income');
    double totalWeeklyExpenses = 0.0;
    for (final e in thisWeeksExpenses) {
      totalWeeklyExpenses += e.amount;
    }

    final income = _coachProfile?.monthlyIncome ?? 0.0;
    final weeklyIncomeBaseline = income / 4.0;
    _thisWeekSavedAmount = weeklyIncomeBaseline - totalWeeklyExpenses;

    final richWeeklySpendingMap = await CoachService.buildWeeklySpendingContext(userId);

    // Call BOTH Gemini APIs concurrently in parallel using Future.wait to half cache-miss latency!
    final results = await Future.wait([
      AIService.generateGoalPlan(
        goalId: _currentGoal!.id,
        goalName: _currentGoal!.goalName,
        targetAmount: _currentGoal!.targetAmount,
        deadline: _currentGoal!.deadline.toIso8601String().substring(0, 10),
        monthlyIncome: _coachProfile?.monthlyIncome ?? 0.0,
        dataSource: _dataSource,
        spendingContext: spendingContext,
        dataWindowWeeks: weeks,
        forceRefresh: forceRefresh,
      ),
      AIService.generateWeeklyNudges(
        goalId: _currentGoal!.id,
        goalName: _currentGoal!.goalName,
        monthlySavingsTarget: _currentGoal!.monthlySavingsTarget ?? 0.0,
        thisWeekSpending: richWeeklySpendingMap,
        streak: _currentGoal!.currentStreak,
        forceRefresh: forceRefresh,
      ),
    ]);

    _goalPlan = results[0];
    _weeklyNudges = results[1];

    if (_goalPlan == null) {
      final nowVal = DateTime.now();
      final differenceVal = _currentGoal!.deadline.difference(nowVal).inDays;
      final monthsVal = (differenceVal / 30.0).ceil().clamp(1, 12);
      final monthlySavingsTargetVal = _currentGoal!.targetAmount / monthsVal;

      final List<Map<String, dynamic>> fallbackBreakdown = [];
      for (int i = 0; i < monthsVal; i++) {
        final monthDate = DateTime(nowVal.year, nowVal.month + i);
        final monthName = DateFormat('MMMM yyyy').format(monthDate);
        fallbackBreakdown.add({
          'month': monthName,
          'save': monthlySavingsTargetVal,
          'suggested_cuts': [
            'Food: reduce dining out by ₹${(monthlySavingsTargetVal * 0.15).round()}',
            'Entertainment: limit subscriptions by ₹${(monthlySavingsTargetVal * 0.1).round()}'
          ],
        });
      }

      _goalPlan = {
        'monthly_savings_target': monthlySavingsTargetVal,
        'months_to_goal': monthsVal,
        'plan_summary': 'Local Savings Plan: Steadily save to achieve your target goal of ₹${_currentGoal!.targetAmount} by ${_currentGoal!.deadline.toIso8601String().substring(0, 10)}.',
        'monthly_breakdown': fallbackBreakdown,
        'confidence': 'medium',
      };
    }

    // Prorate mid-month if user just set the goal today
    if (_goalPlan != null && _goalPlan!['monthly_breakdown'] != null) {
      final breakdown = _goalPlan!['monthly_breakdown'] as List;
      if (breakdown.isNotEmpty) {
        final firstMonth = breakdown.first as Map<String, dynamic>;
        final now = DateTime.now();
        // Check if the first breakdown month matches this month
        final lastDay = DateTime(now.year, now.month + 1, 0).day;
        final remainingDays = lastDay - now.day + 1;

        if (remainingDays < lastDay && remainingDays > 0) {
          final originalSave = (firstMonth['save'] as num).toDouble();
          final proratedSave = originalSave * (remainingDays / lastDay);
          firstMonth['save'] = proratedSave.roundToDouble();
          firstMonth['is_prorated'] = true;
          firstMonth['remaining_days'] = remainingDays;
        }
      }
    }
  }

  // ── Onboarding and Setup Actions ──────────────────────────────────────────

  Future<void> setupGoal({
    required String goalName,
    required double targetAmount,
    required DateTime deadline,
    double? monthlyIncome,
    double? food,
    double? transport,
    double? entertainment,
    GamificationProvider? gamification,
  }) async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return;

    _isLoading = true;
    notifyListeners();

    // 1. Optimistic Update (Local first)
    final goalId = _uuid.v4();
    final profileId = _coachProfile?.id ?? _uuid.v4();

    final monthsToDeadline = deadline.difference(DateTime.now()).inDays / 30.0;
    final estimatedSavingsTarget = monthsToDeadline > 0 ? targetAmount / monthsToDeadline : targetAmount;

    final optimisticGoal = CoachGoal(
      id: goalId,
      userId: userId,
      goalName: goalName,
      targetAmount: targetAmount,
      deadline: deadline,
      monthlySavingsTarget: estimatedSavingsTarget,
      dataSource: _dataSource,
      createdAt: DateTime.now(),
    );

    final optimisticProfile = CoachProfile(
      id: profileId,
      userId: userId,
      monthlyIncome: monthlyIncome ?? _coachProfile?.monthlyIncome,
      foodEstimate: food ?? _coachProfile?.foodEstimate,
      transportEstimate: transport ?? _coachProfile?.transportEstimate,
      entertainmentEstimate: entertainment ?? _coachProfile?.entertainmentEstimate,
      upgradedToActual: _dataSource == 'actual',
      createdAt: DateTime.now(),
    );

    final oldGoal = _currentGoal;
    final oldProfile = _coachProfile;

    _currentGoal = optimisticGoal;
    _coachProfile = optimisticProfile;
    notifyListeners();

    try {
      // 2. DB Sync
      _coachProfile = await CoachService.saveProfile(optimisticProfile);
      _currentGoal = await CoachService.createGoal(optimisticGoal);

      // 3. AI Plan generation (remote)
      await _fetchPlanAndNudges(userId);

      // 4. Update the saving target in DB with exact calculation from Gemini plan
      if (_goalPlan != null && _goalPlan!['monthly_savings_target'] != null) {
        final geminiTarget = (_goalPlan!['monthly_savings_target'] as num).toDouble();
        _currentGoal = _currentGoal!.copyWith(monthlySavingsTarget: geminiTarget);
        await CoachService.updateGoal(_currentGoal!);
      }
    } catch (e) {
      if (e is TimeoutException || e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        // Timeout safeguard: keep optimistic items so UI proceeds cleanly
        return;
      }
      // Revert state on hard database/validation failure
      _currentGoal = oldGoal;
      _coachProfile = oldProfile;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changeGoal({
    required String goalName,
    required double targetAmount,
    required DateTime deadline,
    double? monthlyIncome,
    double? food,
    double? transport,
    double? entertainment,
  }) async {
    if (_currentGoal != null) {
      // Delete old goal from Supabase
      await CoachService.deleteGoal(_currentGoal!.id);
    }
    
    // Setup the new goal (streak resets to 0 automatically)
    await setupGoal(
      goalName: goalName,
      targetAmount: targetAmount,
      deadline: deadline,
      monthlyIncome: monthlyIncome,
      food: food,
      transport: transport,
      entertainment: entertainment,
    );
  }

  Future<void> addManualSaving({
    required double amount,
    String? note,
    required DateTime date,
  }) async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null || _currentGoal == null) return;

    _isLoading = true;
    notifyListeners();

    final optimisticSaving = CoachManualSaving(
      id: const Uuid().v4(),
      userId: userId,
      goalId: _currentGoal!.id,
      amount: amount,
      note: note,
      date: date,
      createdAt: DateTime.now(),
    );

    // Optimistic insert
    _manualSavings = [optimisticSaving, ..._manualSavings];
    notifyListeners();

    try {
      final saved = await CoachService.addManualSaving(optimisticSaving);
      // Replace with real one
      _manualSavings = _manualSavings.map((s) => s.id == optimisticSaving.id ? saved : s).toList();
      notifyListeners();
    } catch (e) {
      if (e is TimeoutException || e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        // Safe timeout logic
        return;
      }
      // Revert on failure
      _manualSavings = _manualSavings.where((s) => s.id != optimisticSaving.id).toList();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateSalaryDay(int day) async {
    if (_coachProfile == null) return;

    final oldProfile = _coachProfile;
    final updatedProfile = _coachProfile!.copyWith(salaryDay: day);

    // Optimistic UI update
    _coachProfile = updatedProfile;
    notifyListeners();

    try {
      _coachProfile = await CoachService.saveProfile(updatedProfile);
      notifyListeners();
    } catch (e) {
      if (e is TimeoutException || e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        return;
      }
      _coachProfile = oldProfile;
      notifyListeners();
      rethrow;
    }
  }
}
