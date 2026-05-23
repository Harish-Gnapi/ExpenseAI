import '../models/goal.dart';
import '../models/goal_contribution.dart';
import 'supabase_service.dart';

class GoalService {
  static final _client = SupabaseService.client;

  // ── Goals CRUD ────────────────────────────────────────────────────────────

  static Future<List<FinancialGoal>> fetchGoals(String userId) async {
    final data = await _client
        .from('financial_goals')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (data as List).map((e) => FinancialGoal.fromJson(e)).toList();
  }

  static Future<FinancialGoal> createGoal(FinancialGoal goal) async {
    try {
      final data = await _client
          .from('financial_goals')
          .insert(goal.toJson())
          .select()
          .single();
      return FinancialGoal.fromJson(data);
    } catch (e) {
      if (e.toString().contains('frequency') || e.toString().contains('column')) {
        final json = goal.toJson()..remove('frequency');
        final data = await _client
            .from('financial_goals')
            .insert(json)
            .select()
            .single();
        return FinancialGoal.fromJson(data);
      }
      rethrow;
    }
  }

  static Future<void> updateGoal(FinancialGoal goal) async {
    try {
      await _client
          .from('financial_goals')
          .update(goal.toJson())
          .eq('id', goal.id);
    } catch (e) {
      if (e.toString().contains('frequency') || e.toString().contains('column')) {
        final json = goal.toJson()..remove('frequency');
        await _client
            .from('financial_goals')
            .update(json)
            .eq('id', goal.id);
        return;
      }
      rethrow;
    }
  }

  static Future<void> deleteGoal(String goalId) async {
    await _client.from('financial_goals').delete().eq('id', goalId);
  }

  // ── Contributions ─────────────────────────────────────────────────────────

  static Future<List<GoalContribution>> fetchContributions(
      String goalId) async {
    final data = await _client
        .from('goal_contributions')
        .select()
        .eq('goal_id', goalId)
        .order('date', ascending: false);
    return (data as List).map((e) => GoalContribution.fromJson(e)).toList();
  }

  static Future<GoalContribution> addContribution(
      GoalContribution contribution) async {
    final data = await _client
        .from('goal_contributions')
        .insert(contribution.toJson())
        .select()
        .single();
    return GoalContribution.fromJson(data);
  }

  static Future<void> deleteContribution(String contributionId) async {
    await _client
        .from('goal_contributions')
        .delete()
        .eq('id', contributionId);
  }

  /// Recalculates goal's current_amount from all contributions and updates.
  static Future<double> recalculateGoalAmount(String goalId) async {
    final contributions = await fetchContributions(goalId);
    final total = contributions.fold<double>(0, (sum, c) => sum + c.amount);
    await _client.from('financial_goals').update({
      'current_amount': total,
      'is_completed': false,
    }).eq('id', goalId);
    return total;
  }

  /// Marks goal as completed.
  static Future<void> markCompleted(String goalId) async {
    await _client.from('financial_goals').update({
      'is_completed': true,
    }).eq('id', goalId);
  }
}
